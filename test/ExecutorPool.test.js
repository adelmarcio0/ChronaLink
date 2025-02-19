const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ExecutorPool", function () {
  let accessRegistry, executorPool;
  let admin, executor1, executor2, other;
  const rewardPerExecution = ethers.parseEther("0.01");

  beforeEach(async function () {
    [admin, executor1, executor2, other] = await ethers.getSigners();

    const AccessRegistry = await ethers.getContractFactory("AccessRegistry");
    accessRegistry = await AccessRegistry.deploy(admin.address);
    await accessRegistry.waitForDeployment();

    const ExecutorPool = await ethers.getContractFactory("ExecutorPool");
    executorPool = await ExecutorPool.deploy(
      await accessRegistry.getAddress(),
      rewardPerExecution
    );
    await executorPool.waitForDeployment();
  });

  describe("Deployment", function () {
    it("Should set the correct access registry", async function () {
      expect(await executorPool.accessRegistry()).to.equal(
        await accessRegistry.getAddress()
      );
    });

    it("Should set the correct reward per execution", async function () {
      expect(await executorPool.rewardPerExecution()).to.equal(rewardPerExecution);
    });
  });

  describe("Executor Registration", function () {
    it("Should register new executor", async function () {
      await executorPool.connect(admin).registerExecutor(executor1.address);
      expect(await executorPool.isActiveExecutor(executor1.address)).to.be.true;
    });

    it("Should emit ExecutorRegistered event", async function () {
      await expect(executorPool.connect(admin).registerExecutor(executor1.address))
        .to.emit(executorPool, "ExecutorRegistered")
        .withArgs(executor1.address, await ethers.provider.getBlock("latest").then(b => b.timestamp + 1));
    });

    it("Should grant executor role in AccessRegistry", async function () {
      await executorPool.connect(admin).registerExecutor(executor1.address);
      expect(await accessRegistry.isExecutor(executor1.address)).to.be.true;
    });

    it("Should fail to register zero address", async function () {
      await expect(
        executorPool.connect(admin).registerExecutor(ethers.ZeroAddress)
      ).to.be.revertedWith("Invalid executor address");
    });

    it("Should fail if non-admin tries to register", async function () {
      await expect(
        executorPool.connect(other).registerExecutor(executor1.address)
      ).to.be.revertedWith("Only admin can call this");
    });

    it("Should fail to register already registered executor", async function () {
      await executorPool.connect(admin).registerExecutor(executor1.address);
      await expect(
        executorPool.connect(admin).registerExecutor(executor1.address)
      ).to.be.revertedWith("Executor already registered");
    });
  });

  describe("Executor Deactivation", function () {
    beforeEach(async function () {
      await executorPool.connect(admin).registerExecutor(executor1.address);
    });

    it("Should deactivate executor", async function () {
      await executorPool.connect(admin).deactivateExecutor(executor1.address);
      expect(await executorPool.isActiveExecutor(executor1.address)).to.be.false;
    });

    it("Should emit ExecutorDeactivated event", async function () {
      await expect(executorPool.connect(admin).deactivateExecutor(executor1.address))
        .to.emit(executorPool, "ExecutorDeactivated");
    });

    it("Should revoke executor role", async function () {
      await executorPool.connect(admin).deactivateExecutor(executor1.address);
      expect(await accessRegistry.isExecutor(executor1.address)).to.be.false;
    });

    it("Should fail to deactivate non-active executor", async function () {
      await executorPool.connect(admin).deactivateExecutor(executor1.address);
      await expect(
        executorPool.connect(admin).deactivateExecutor(executor1.address)
      ).to.be.revertedWith("Executor is not active");
    });
  });

  describe("Reward System", function () {
    beforeEach(async function () {
      await executorPool.connect(admin).registerExecutor(executor1.address);
    });

    it("Should reward executor", async function () {
      await executorPool.rewardExecutor(executor1.address);
      
      const executor = await executorPool.getExecutor(executor1.address);
      expect(executor.executionCount).to.equal(1);
      expect(executor.totalRewards).to.equal(rewardPerExecution);
    });

    it("Should emit ExecutorRewarded event", async function () {
      await expect(executorPool.rewardExecutor(executor1.address))
        .to.emit(executorPool, "ExecutorRewarded")
        .withArgs(executor1.address, rewardPerExecution, 1);
    });

    it("Should increment total executions", async function () {
      await executorPool.rewardExecutor(executor1.address);
      expect(await executorPool.totalExecutions()).to.equal(1);
    });

    it("Should track multiple rewards", async function () {
      await executorPool.rewardExecutor(executor1.address);
      await executorPool.rewardExecutor(executor1.address);
      await executorPool.rewardExecutor(executor1.address);
      
      const executor = await executorPool.getExecutor(executor1.address);
      expect(executor.executionCount).to.equal(3);
      expect(executor.totalRewards).to.equal(rewardPerExecution * 3n);
    });

    it("Should fail to reward inactive executor", async function () {
      await executorPool.connect(admin).deactivateExecutor(executor1.address);
      await expect(
        executorPool.rewardExecutor(executor1.address)
      ).to.be.revertedWith("Executor is not active");
    });
  });

  describe("Reward Configuration", function () {
    it("Should update reward per execution", async function () {
      const newReward = ethers.parseEther("0.02");
      await executorPool.connect(admin).updateRewardPerExecution(newReward);
      expect(await executorPool.rewardPerExecution()).to.equal(newReward);
    });

    it("Should emit RewardPerExecutionUpdated event", async function () {
      const newReward = ethers.parseEther("0.02");
      await expect(executorPool.connect(admin).updateRewardPerExecution(newReward))
        .to.emit(executorPool, "RewardPerExecutionUpdated")
        .withArgs(rewardPerExecution, newReward);
    });

    it("Should fail if non-admin tries to update", async function () {
      await expect(
        executorPool.connect(other).updateRewardPerExecution(ethers.parseEther("0.02"))
      ).to.be.revertedWith("Only admin can call this");
    });
  });

  describe("Executor Queries", function () {
    beforeEach(async function () {
      await executorPool.connect(admin).registerExecutor(executor1.address);
      await executorPool.connect(admin).registerExecutor(executor2.address);
    });

    it("Should get all executors", async function () {
      const executors = await executorPool.getAllExecutors();
      expect(executors.length).to.equal(2);
      expect(executors).to.include(executor1.address);
      expect(executors).to.include(executor2.address);
    });

    it("Should get active executor count", async function () {
      expect(await executorPool.getActiveExecutorCount()).to.equal(2);
      
      await executorPool.connect(admin).deactivateExecutor(executor1.address);
      expect(await executorPool.getActiveExecutorCount()).to.equal(1);
    });

    it("Should get executor details", async function () {
      await executorPool.rewardExecutor(executor1.address);
      
      const executor = await executorPool.getExecutor(executor1.address);
      expect(executor.executorAddress).to.equal(executor1.address);
      expect(executor.isActive).to.be.true;
      expect(executor.executionCount).to.equal(1);
      expect(executor.totalRewards).to.equal(rewardPerExecution);
    });
  });
});

