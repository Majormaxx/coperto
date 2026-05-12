import { Command } from "commander";
import chalk from "chalk";
import { getAccount, getProvider, getAddresses } from "../lib/starknet.js";
import { Contract } from "starknet";

// Minimal ABI for reading position info
const WRAPPER_ABI = [
  {
    name: "get",
    type: "function",
    inputs: [{ name: "position_id", type: "core::integer::u64" }],
    outputs: [{ type: "coperto::position_wrapper::PositionInfo" }],
    state_mutability: "view",
  },
] as const;

export function statusCommand(): Command {
  return new Command("status")
    .description("Show open LP positions and shielded balances")
    .option("--position-id <id>", "Query a specific position")
    .action(async (opts) => {
      const account = getAccount();
      const provider = getProvider();
      const addrs = getAddresses();

      console.log(chalk.cyan("Coperto status"));
      console.log(chalk.dim(`Account: ${account.address}`));
      console.log(chalk.dim(`Network: ${process.env.NETWORK ?? "sepolia"}`));
      console.log(chalk.dim(`Helper:  ${addrs.helper}`));
      console.log();

      if (opts.positionId) {
        try {
          const wrapper = new Contract(
            WRAPPER_ABI,
            addrs.helper,
            provider
          );
          // TODO: query CopertoPositionWrapper for position info
          console.log(chalk.dim(`Querying position ${opts.positionId}...`));
          console.log(
            chalk.yellow("Position query not yet wired — contracts not deployed.")
          );
        } catch (e) {
          console.error(chalk.red("Failed to query position"), e);
        }
      } else {
        console.log(chalk.dim("No positions specified. Use --position-id <id>"));
        console.log(
          chalk.yellow(
            "Full balance scan requires STRK20 viewing key — available once testnet is live."
          )
        );
      }
    });
}
