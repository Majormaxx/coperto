import { Command } from "commander";
import chalk from "chalk";
import { getAccount, getAddresses } from "../lib/starknet.js";

export function depositCommand(): Command {
  return new Command("deposit")
    .description("Shield tokens and open a concentrated liquidity position")
    .requiredOption("--token0 <address>", "Token 0 contract address")
    .requiredOption("--token1 <address>", "Token 1 contract address")
    .requiredOption("--amount0 <amount>", "Amount of token0 (in base units)")
    .requiredOption("--amount1 <amount>", "Amount of token1 (in base units)")
    .requiredOption("--tick-lower <tick>", "Lower tick bound")
    .requiredOption("--tick-upper <tick>", "Upper tick bound")
    .option("--fee <fee>", "Pool fee tier", "3000")
    .option("--min-liquidity <liq>", "Minimum liquidity to accept", "0")
    .action(async (opts) => {
      const account = getAccount();
      const addrs = getAddresses();

      console.log(chalk.cyan("Opening shielded LP position..."));
      console.log(chalk.dim(`Account: ${account.address}`));
      console.log(chalk.dim(`Pool: token0=${opts.token0} token1=${opts.token1}`));
      console.log(chalk.dim(`Range: [${opts.tickLower}, ${opts.tickUpper}]`));
      console.log(chalk.dim(`Amounts: ${opts.amount0} / ${opts.amount1}`));

      // Flow:
      // 1. Generate ZK proof with actions:
      //    UseNote(token0), UseNote(token1)
      //    CreateNote(cLP, salt=1, depositor=helper)
      //    Withdraw(token0+token1 -> helper)
      //    Invoke(helper.add_liquidity, [pool_key, bounds, min_liq, note_id, ...])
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
