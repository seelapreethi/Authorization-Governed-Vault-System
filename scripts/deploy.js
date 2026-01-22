const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();

  console.log("Deployer address:", deployer.address);

  const AuthorizationManager = await hre.ethers.getContractFactory("AuthorizationManager");
  const authManager = await AuthorizationManager.deploy();
  await authManager.waitForDeployment();

  console.log("AuthorizationManager deployed to:", await authManager.getAddress());

  const SecureVault = await hre.ethers.getContractFactory("SecureVault");
  const vault = await SecureVault.deploy();
  await vault.waitForDeployment();

  console.log("SecureVault deployed to:", await vault.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
