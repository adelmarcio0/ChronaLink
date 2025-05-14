const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ExecutionGuard", function () {
  let accessRegistry, executionGuard;
  let admin, other;
  const GuardType = { None: 0, TreasuryBalance: 1, OraclePrice: 2, RoleCheck: 3, Custom: 4 };

  beforeEach(async function () {
    [admin, other] = await ethers.getSigners();

    const AccessRegistry = await ethers.getContractFactory("AccessRegistry");
    accessRegistry = await AccessRegistry.deploy(admin.address);
    await accessRegistry.waitForDeployment();

    const ExecutionGuard = await ethers.getContractFactory("ExecutionGuard");
    executionGuard = await ExecutionGuard.deploy(await accessRegistry.getAddress());
    await executionGuard.waitForDeployment();
  });

  describe("Deployment", function () {
    it("Should set the correct access registry", async function () {
      expect(await executionGuard.accessRegistry()).to.equal(
        await accessRegistry.getAddress()
      );
    });
  });

  describe("Guard Configuration", function () {
    it("Should configure a treasury balance guard", async function () {
      const jobId = 1;
      const threshold = ethers.parseEther("1.0");
      const treasuryAddress = other.address;

      await executionGuard.connect(admin).configureGuard(
        jobId,
        GuardType.TreasuryBalance,
        threshold,
        treasuryAddress,
        "0x"
      );

      const guard = await executionGuard.getGuard(jobId);
      expect(guard.guardType).to.equal(GuardType.TreasuryBalance);
      expect(guard.threshold).to.equal(threshold);
      expect(guard.targetAddress).to.equal(treasuryAddress);
    });

    it("Should emit GuardConfigured event", async function () {
      const jobId = 1;
      const threshold = ethers.parseEther("1.0");

      await expect(
        executionGuard.connect(admin).configureGuard(
          jobId,
          GuardType.TreasuryBalance,
          threshold,
          other.address,
          "0x"
        )
      ).to.emit(executionGuard, "GuardConfigured");
    });

    it("Should fail if non-admin tries to configure", async function () {
      await expect(
        executionGuard.connect(other).configureGuard(
          1,
          GuardType.TreasuryBalance,
          ethers.parseEther("1.0"),
          other.address,
          "0x"
        )
      ).to.be.revertedWith("Only admin can call this");
    });
  });

  describe("Guard Validation", function () {
    beforeEach(async function () {
      await accessRegistry.connect(admin).grantJobOwnerRole(other.address);
    });

    it("Should pass validation for None guard type", async function () {
      const jobId = 1;
      
      const [passed, reason] = await executionGuard.validateExecution(jobId);
      expect(passed).to.be.true;
      expect(reason).to.equal("No guard configured");
    });

    it("Should validate treasury balance guard", async function () {
      const jobId = 1;
      const threshold = ethers.parseEther("0.5");
      
      // Send ETH to other address
      await admin.sendTransaction({
        to: other.address,
        value: ethers.parseEther("1.0")
      });

      await executionGuard.connect(admin).configureGuard(
        jobId,
        GuardType.TreasuryBalance,
        threshold,
        other.address,
        "0x"
      );

      const [passed] = await executionGuard.validateExecution(jobId);
      expect(passed).to.be.true;
    });

    it("Should fail treasury balance guard with insufficient balance", async function () {
      const jobId = 1;
      const threshold = ethers.parseEther("10.0");

      await executionGuard.connect(admin).configureGuard(
        jobId,
        GuardType.TreasuryBalance,
        threshold,
        other.address,
        "0x"
      );

      const [passed, reason] = await executionGuard.validateExecution(jobId);
      expect(passed).to.be.false;
      expect(reason).to.equal("Insufficient treasury balance");
    });

    it("Should validate role check guard", async function () {
      const jobId = 1;

      await executionGuard.connect(admin).configureGuard(
        jobId,
        GuardType.RoleCheck,
        0,
        other.address,
        "0x"
      );

      const [passed] = await executionGuard.validateExecution(jobId);
      expect(passed).to.be.true;
    });
  });

  describe("Guard Enable/Disable", function () {
    it("Should enable guard", async function () {
      const jobId = 1;
      
      await executionGuard.connect(admin).configureGuard(
        jobId,
        GuardType.TreasuryBalance,
        ethers.parseEther("1.0"),
        other.address,
        "0x"
      );

      await executionGuard.connect(admin).disableGuard(jobId);
      await executionGuard.connect(admin).enableGuard(jobId);

      const guard = await executionGuard.getGuard(jobId);
      expect(guard.enabled).to.be.true;
    });

    it("Should disable guard", async function () {
      const jobId = 1;
      
      await executionGuard.connect(admin).configureGuard(
        jobId,
        GuardType.TreasuryBalance,
        ethers.parseEther("1.0"),
        other.address,
        "0x"
      );

      await executionGuard.connect(admin).disableGuard(jobId);

      const guard = await executionGuard.getGuard(jobId);
      expect(guard.enabled).to.be.false;
    });

    it("Should emit GuardEnabled event", async function () {
      const jobId = 1;
      
      await executionGuard.connect(admin).configureGuard(
        jobId,
        GuardType.TreasuryBalance,
        ethers.parseEther("1.0"),
        other.address,
        "0x"
      );

      await expect(executionGuard.connect(admin).enableGuard(jobId))
        .to.emit(executionGuard, "GuardEnabled");
    });

    it("Should emit GuardDisabled event", async function () {
      const jobId = 1;
      
      await executionGuard.connect(admin).configureGuard(
        jobId,
        GuardType.TreasuryBalance,
        ethers.parseEther("1.0"),
        other.address,
        "0x"
      );

      await expect(executionGuard.connect(admin).disableGuard(jobId))
        .to.emit(executionGuard, "GuardDisabled");
    });
  });
});

