#!/usr/bin/env node
import { Command } from "commander";
import { setupCommand } from "./commands/setup.js";
import { depositCommand } from "./commands/deposit.js";
import { withdrawCommand } from "./commands/withdraw.js";
import { statusCommand } from "./commands/status.js";

const program = new Command();

program
  .name("coperto")
  .description("Privacy-shielded LP on Ekubo via STRK20")
  .version("0.1.0");

program.addCommand(setupCommand());
program.addCommand(depositCommand());
program.addCommand(withdrawCommand());
program.addCommand(statusCommand());

program.parseAsync(process.argv);
