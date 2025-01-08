const { expect } = require("chai");
const { ethers } = require("hardhat");
const { time } = require("@nomicfoundation/hardhat-network-helpers");

describe("JobRegistry", function () {
  let jobRegistry;
  let owner, target, other;
  const ScheduleType = { OneTime: 0, Recurring: 1, Cron: 2 };
  const JobStatus = { Active: 0, Paused: 1, Cancelled: 2, Completed: 3 };

  beforeEach(async function () {
    [owner, target, other] = await ethers.getSigners();

    const JobRegistry = await ethers.getContractFactory("JobRegistry");
    jobRegistry = await JobRegistry.deploy();
    await jobRegistry.waitForDeployment();
  });

  describe("Job Registration", function () {
    it("Should register a one-time job", async function () {
      const startTime = (await time.latest()) + 3600; // 1 hour from now
      const endTime = startTime + 86400; // 1 day after start

      const jobId = await jobRegistry.registerJob.staticCall(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );

      await jobRegistry.registerJob(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );

      const job = await jobRegistry.getJob(jobId);
      expect(job.owner).to.equal(owner.address);
      expect(job.target).to.equal(target.address);
      expect(job.scheduleType).to.equal(ScheduleType.OneTime);
    });

    it("Should register a recurring job", async function () {
      const startTime = (await time.latest()) + 3600;
      const endTime = startTime + 86400;
      const interval = 3600; // 1 hour interval

      const jobId = await jobRegistry.registerJob.staticCall(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.Recurring,
        "",
        interval,
        startTime,
        endTime
      );

      await jobRegistry.registerJob(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.Recurring,
        "",
        interval,
        startTime,
        endTime
      );

      const job = await jobRegistry.getJob(jobId);
      expect(job.interval).to.equal(interval);
      expect(job.scheduleType).to.equal(ScheduleType.Recurring);
    });

    it("Should register a cron job", async function () {
      const startTime = (await time.latest()) + 3600;
      const endTime = startTime + 86400;
      const cronRule = "0 0 * * *"; // Daily at midnight

      const jobId = await jobRegistry.registerJob.staticCall(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.Cron,
        cronRule,
        0,
        startTime,
        endTime
      );

      await jobRegistry.registerJob(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.Cron,
        cronRule,
        0,
        startTime,
        endTime
      );

      const job = await jobRegistry.getJob(jobId);
      expect(job.cronRule).to.equal(cronRule);
      expect(job.scheduleType).to.equal(ScheduleType.Cron);
    });

    it("Should emit JobRegistered event", async function () {
      const startTime = (await time.latest()) + 3600;
      const endTime = startTime + 86400;

      await expect(
        jobRegistry.registerJob(
          owner.address,
          target.address,
          "0x12345678",
          ScheduleType.OneTime,
          "",
          0,
          startTime,
          endTime
        )
      ).to.emit(jobRegistry, "JobRegistered");
    });

    it("Should fail with invalid owner", async function () {
      const startTime = (await time.latest()) + 3600;
      const endTime = startTime + 86400;

      await expect(
        jobRegistry.registerJob(
          ethers.ZeroAddress,
          target.address,
          "0x12345678",
          ScheduleType.OneTime,
          "",
          0,
          startTime,
          endTime
        )
      ).to.be.revertedWith("Invalid owner address");
    });

    it("Should fail with invalid target", async function () {
      const startTime = (await time.latest()) + 3600;
      const endTime = startTime + 86400;

      await expect(
        jobRegistry.registerJob(
          owner.address,
          ethers.ZeroAddress,
          "0x12345678",
          ScheduleType.OneTime,
          "",
          0,
          startTime,
          endTime
        )
      ).to.be.revertedWith("Invalid target address");
    });

    it("Should fail if start time is in the past", async function () {
      const startTime = (await time.latest()) - 3600; // 1 hour ago
      const endTime = startTime + 86400;

      await expect(
        jobRegistry.registerJob(
          owner.address,
          target.address,
          "0x12345678",
          ScheduleType.OneTime,
          "",
          0,
          startTime,
          endTime
        )
      ).to.be.revertedWith("Start time must be in the future");
    });
  });

  describe("Schedule Validation", function () {
    let jobId;
    let startTime, endTime;

    beforeEach(async function () {
      startTime = (await time.latest()) + 3600;
      endTime = startTime + 86400;

      jobId = await jobRegistry.registerJob.staticCall(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );

      await jobRegistry.registerJob(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );
    });

    it("Should validate schedule correctly", async function () {
      await time.increaseTo(startTime);
      expect(await jobRegistry.validateSchedule(jobId, startTime)).to.be.true;
    });

    it("Should fail validation if paused", async function () {
      await jobRegistry.updateJobStatus(jobId, JobStatus.Paused);
      expect(await jobRegistry.validateSchedule(jobId, startTime)).to.be.false;
    });

    it("Should fail validation before start time", async function () {
      const beforeStart = startTime - 1;
      expect(await jobRegistry.validateSchedule(jobId, beforeStart)).to.be.false;
    });

    it("Should fail validation after end time", async function () {
      const afterEnd = endTime + 1;
      expect(await jobRegistry.validateSchedule(jobId, afterEnd)).to.be.false;
    });
  });

  describe("Job Execution Recording", function () {
    let jobId;
    let startTime, endTime;

    beforeEach(async function () {
      startTime = (await time.latest()) + 3600;
      endTime = startTime + 86400;

      jobId = await jobRegistry.registerJob.staticCall(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );

      await jobRegistry.registerJob(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );
    });

    it("Should record execution", async function () {
      await time.increaseTo(startTime);
      await jobRegistry.recordExecution(jobId, startTime);

      const job = await jobRegistry.getJob(jobId);
      expect(job.lastExecutionTime).to.equal(startTime);
      expect(job.executionCount).to.equal(1);
    });

    it("Should complete one-time job after execution", async function () {
      await time.increaseTo(startTime);
      await jobRegistry.recordExecution(jobId, startTime);

      const job = await jobRegistry.getJob(jobId);
      expect(job.status).to.equal(JobStatus.Completed);
    });

    it("Should emit JobExecuted event", async function () {
      await time.increaseTo(startTime);
      await expect(jobRegistry.recordExecution(jobId, startTime))
        .to.emit(jobRegistry, "JobExecuted");
    });
  });

  describe("Job Queries", function () {
    it("Should get jobs by owner", async function () {
      const startTime = (await time.latest()) + 3600;
      const endTime = startTime + 86400;

      await jobRegistry.registerJob(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );

      await jobRegistry.registerJob(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );

      const jobs = await jobRegistry.getJobsByOwner(owner.address);
      expect(jobs.length).to.equal(2);
    });

    it("Should get current job ID", async function () {
      const initialId = await jobRegistry.getCurrentJobId();
      
      const startTime = (await time.latest()) + 3600;
      const endTime = startTime + 86400;

      await jobRegistry.registerJob(
        owner.address,
        target.address,
        "0x12345678",
        ScheduleType.OneTime,
        "",
        0,
        startTime,
        endTime
      );

      const newId = await jobRegistry.getCurrentJobId();
      expect(newId).to.equal(initialId + 1n);
    });
  });
});

