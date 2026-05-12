import { Command } from "commander";
import chalk from "chalk";
import { getAccount, getAddresses } from "../lib/starknet.js";

export function setupCommand(): Command {
  return new Command("setup")
    .description("Register your viewing key with the STRK20 pool (one-time)")
    .action(async () => {
      console.log(chalk.cyan("Setting up Coperto..."));

      const account = getAccount();
      const { pool } = getAddresses();

      console.log(chalk.dim(`Account: ${account.address}`));
      console.log(chalk.dim(`STRK20 Pool: ${pool}`));

      // TODO: construct and submit SetViewingKey action to STRK20 pool
      // Requires STRK20 client-side SDK for ZK proof generation.
      // Interface to be confirmed once STRK20 testnet is live.
      console.log(
        chalk.yellow(
          "STRK20 proof SDK not yet available — update once testnet is live."
        )
      );
    });
}
