import { Command } from "commander";
import chalk from "chalk";
import { getAccount, getAddresses } from "../lib/starknet.js";

export function withdrawCommand(): Command {
  return new Command("withdraw")
    .description("Close a position and unshield tokens")
    .option("--position-id <id>", "Specific Ekubo position ID to close")
    .option("--all", "Close all open positions")
    .option("--min-amount0 <amount>", "Minimum token0 to receive", "0")
    .option("--min-amount1 <amount>", "Minimum token1 to receive", "0")
    .action(async (opts) => {
      const account = getAccount();
      const addrs = getAddresses();

      if (!opts.positionId && !opts.all) {
        console.error(chalk.red("Specify --position-id <id> or --all"));
        process.exit(1);
      }

      console.log(chalk.cyan("Closing shielded LP position..."));
      console.log(chalk.dim(`Account: ${account.address}`));

      // Flow:
      // 1. Generate ZK proof with actions:
      //    UseNote(cLP open note)
      //    CreateNote(token0, salt=1, depositor=helper)
      //    CreateNote(token1, salt=1, depositor=helper)
      //    Withdraw(cLP -> helper)
      //    Invoke(helper.remove_liquidity, [position_id, liquidity, ...])
      // 2. Submit to paymaster
      //
      // TODO: implement once STRK20 client SDK is available

      console.log(
        chalk.yellow(
          "STRK20 proof SDK not yet available — update once testnet is live."
        )
      );
    });
}
