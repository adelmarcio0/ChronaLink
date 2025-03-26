const { expect } = require("chai");
const { ethers } = require("hardhat");
const { time } = require("@nomicfoundation/hardhat-network-helpers");

describe("TreasuryModule", function () {
  let accessRegistry, treasuryModule;
  let admin, executor, recipient, other;

  beforeEach(async function () {
    [admin, executor, recipient, other] = await ethers.getSigners();

    const AccessRegistry = await ethers.getContractFactory("AccessRegistry");
    accessRegistry = await AccessRegistry.deploy(admin.address);
    await accessRegistry.waitForDeployment();

    const TreasuryModule = await ethers.getContractFactory("TreasuryModule");
    treasuryModule = await TreasuryModule.deploy(await accessRegistry.getAddress());
    await treasuryModule.waitForDeployment();

    await accessRegistry.grantExecutorRole(executor.address);
  });

  describe("ETH Deposits", function () {
    it("Should accept ETH deposits", async function () {
      const amount = ethers.parseEther("1.0");
      
      await treasuryModule.deposit(ethers.ZeroAddress, amount, { value: amount });
      
      expect(await treasuryModule.getTreasuryBalance(ethers.ZeroAddress))
        .to.equal(amount);
    });

    it("Should emit FundsDeposited event", async function () {
      const amount = ethers.parseEther("1.0");
      
      await expect(treasuryModule.deposit(ethers.ZeroAddress, amount, { value: amount }))
        .to.emit(treasuryModule, "FundsDeposited")
        .withArgs(ethers.ZeroAddress, amount, admin.address);
    });

    it("Should accept deposits via receive function", async function () {
      const amount = ethers.parseEther("0.5");
      
      await admin.sendTransaction({
        to: await treasuryModule.getAddress(),
        value: amount
      });
      
      expect(await treasuryModule.getTreasuryBalance(ethers.ZeroAddress))
        .to.equal(amount);
    });
  });

  describe("Payment Scheduling", function () {
    beforeEach(async function () {
      const amount = ethers.parseEther("10.0");
      await treasuryModule.deposit(ethers.ZeroAddress, amount, { value: amount });
    });

    it("Should schedule a payment", async function () {
      const amount = ethers.parseEther("1.0");
      const scheduledTime = (await time.latest()) + 3600;
      
      const paymentId = await treasuryModule.schedulePayment.staticCall(
        ethers.ZeroAddress,
        recipient.address,
        amount,
        scheduledTime,
        "Test payment"
      );
      
      await treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        amount,
        scheduledTime,
        "Test payment"
      );
      
      const payment = await treasuryModule.getPayment(paymentId);
      expect(payment.recipient).to.equal(recipient.address);
      expect(payment.amount).to.equal(amount);
    });

    it("Should emit PaymentScheduled event", async function () {
      const amount = ethers.parseEther("1.0");
      const scheduledTime = (await time.latest()) + 3600;
      
      await expect(treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        amount,
        scheduledTime,
        "Test payment"
      )).to.emit(treasuryModule, "PaymentScheduled");
    });

    it("Should fail with invalid recipient", async function () {
      const amount = ethers.parseEther("1.0");
      const scheduledTime = (await time.latest()) + 3600;
      
      await expect(treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        ethers.ZeroAddress,
        amount,
        scheduledTime,
        "Test payment"
      )).to.be.revertedWith("Invalid recipient");
    });

    it("Should fail with zero amount", async function () {
      const scheduledTime = (await time.latest()) + 3600;
      
      await expect(treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        0,
        scheduledTime,
        "Test payment"
      )).to.be.revertedWith("Amount must be greater than 0");
    });

    it("Should fail if scheduled time is in past", async function () {
      const amount = ethers.parseEther("1.0");
      const scheduledTime = (await time.latest()) - 3600;
      
      await expect(treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        amount,
        scheduledTime,
        "Test payment"
      )).to.be.revertedWith("Scheduled time must be in future");
    });

    it("Should fail if insufficient treasury balance", async function () {
      const amount = ethers.parseEther("20.0");
      const scheduledTime = (await time.latest()) + 3600;
      
      await expect(treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        amount,
        scheduledTime,
        "Test payment"
      )).to.be.revertedWith("Insufficient treasury balance");
    });
  });

  describe("Payment Execution", function () {
    let paymentId;
    let scheduledTime;

    beforeEach(async function () {
      const amount = ethers.parseEther("10.0");
      await treasuryModule.deposit(ethers.ZeroAddress, amount, { value: amount });
      
      scheduledTime = (await time.latest()) + 3600;
      paymentId = await treasuryModule.schedulePayment.staticCall(
        ethers.ZeroAddress,
        recipient.address,
        ethers.parseEther("1.0"),
        scheduledTime,
        "Test payment"
      );
      
      await treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        ethers.parseEther("1.0"),
        scheduledTime,
        "Test payment"
      );
    });

    it("Should execute payment", async function () {
      await time.increaseTo(scheduledTime);
      
      const balanceBefore = await ethers.provider.getBalance(recipient.address);
      await treasuryModule.connect(executor).executePayment(paymentId);
      const balanceAfter = await ethers.provider.getBalance(recipient.address);
      
      expect(balanceAfter - balanceBefore).to.equal(ethers.parseEther("1.0"));
    });

    it("Should emit PaymentExecuted event", async function () {
      await time.increaseTo(scheduledTime);
      
      await expect(treasuryModule.connect(executor).executePayment(paymentId))
        .to.emit(treasuryModule, "PaymentExecuted");
    });

    it("Should mark payment as executed", async function () {
      await time.increaseTo(scheduledTime);
      await treasuryModule.connect(executor).executePayment(paymentId);
      
      const payment = await treasuryModule.getPayment(paymentId);
      expect(payment.executed).to.be.true;
    });

    it("Should fail if payment not ready", async function () {
      await expect(
        treasuryModule.connect(executor).executePayment(paymentId)
      ).to.be.revertedWith("Payment not ready");
    });

    it("Should fail if already executed", async function () {
      await time.increaseTo(scheduledTime);
      await treasuryModule.connect(executor).executePayment(paymentId);
      
      await expect(
        treasuryModule.connect(executor).executePayment(paymentId)
      ).to.be.revertedWith("Payment already executed");
    });

    it("Should fail if non-executor tries to execute", async function () {
      await time.increaseTo(scheduledTime);
      
      await expect(
        treasuryModule.connect(other).executePayment(paymentId)
      ).to.be.revertedWith("Only executor can call this");
    });
  });

  describe("Payment Cancellation", function () {
    let paymentId;

    beforeEach(async function () {
      const amount = ethers.parseEther("10.0");
      await treasuryModule.deposit(ethers.ZeroAddress, amount, { value: amount });
      
      const scheduledTime = (await time.latest()) + 3600;
      paymentId = await treasuryModule.schedulePayment.staticCall(
        ethers.ZeroAddress,
        recipient.address,
        ethers.parseEther("1.0"),
        scheduledTime,
        "Test payment"
      );
      
      await treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        ethers.parseEther("1.0"),
        scheduledTime,
        "Test payment"
      );
    });

    it("Should cancel payment", async function () {
      await treasuryModule.connect(admin).cancelPayment(paymentId);
      
      const payment = await treasuryModule.getPayment(paymentId);
      expect(payment.executed).to.be.true;
    });

    it("Should emit PaymentCancelled event", async function () {
      await expect(treasuryModule.connect(admin).cancelPayment(paymentId))
        .to.emit(treasuryModule, "PaymentCancelled");
    });
  });

  describe("Treasury Queries", function () {
    it("Should get recipient payments", async function () {
      const amount = ethers.parseEther("10.0");
      await treasuryModule.deposit(ethers.ZeroAddress, amount, { value: amount });
      
      const scheduledTime = (await time.latest()) + 3600;
      
      await treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        ethers.parseEther("1.0"),
        scheduledTime,
        "Payment 1"
      );
      
      await treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        ethers.parseEther("2.0"),
        scheduledTime,
        "Payment 2"
      );
      
      const payments = await treasuryModule.getRecipientPayments(recipient.address);
      expect(payments.length).to.equal(2);
    });

    it("Should check if payment can be executed", async function () {
      const amount = ethers.parseEther("10.0");
      await treasuryModule.deposit(ethers.ZeroAddress, amount, { value: amount });
      
      const scheduledTime = (await time.latest()) + 3600;
      const paymentId = await treasuryModule.schedulePayment.staticCall(
        ethers.ZeroAddress,
        recipient.address,
        ethers.parseEther("1.0"),
        scheduledTime,
        "Test payment"
      );
      
      await treasuryModule.schedulePayment(
        ethers.ZeroAddress,
        recipient.address,
        ethers.parseEther("1.0"),
        scheduledTime,
        "Test payment"
      );
      
      expect(await treasuryModule.canExecutePayment(paymentId)).to.be.false;
      
      await time.increaseTo(scheduledTime);
      expect(await treasuryModule.canExecutePayment(paymentId)).to.be.true;
    });
  });
});

