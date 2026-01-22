const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SecureVault + AuthorizationManager", function () {
  let AuthorizationManager, SecureVault;
  let authManager, vault;
  let deployer, user;

  beforeEach(async function () {
    [deployer, user] = await ethers.getSigners();

    AuthorizationManager = await ethers.getContractFactory("AuthorizationManager");
    authManager = await AuthorizationManager.deploy();
    await authManager.waitForDeployment();
    await authManager.initialize(deployer.address);

    SecureVault = await ethers.getContractFactory("SecureVault");
    vault = await SecureVault.deploy();
    await vault.waitForDeployment();
    await vault.initialize(authManager.target);
  });

  it("should accept deposits", async function () {
    const depositAmount = ethers.parseEther("1");
    await deployer.sendTransaction({ to: vault.target, value: depositAmount });
    const balance = await vault.totalBalance();
    expect(balance).to.equal(depositAmount);
  });

  it("should revert withdrawal without authorization", async function () {
    const amount = ethers.parseEther("1");
    const fakeAuthId = ethers.keccak256(ethers.toUtf8Bytes("fake"));
    const fakeSig = "0x";

    await expect(
      vault.withdraw(user.address, amount, fakeAuthId, fakeSig)
    ).to.be.revertedWith("Invalid authorization");
  });
});
