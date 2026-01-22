#!/bin/sh

# Start Hardhat node in the background
npx hardhat node &

# Wait a few seconds for node to be ready
sleep 5

# Run the deployment script
npx hardhat run scripts/deploy.js --network localhost
