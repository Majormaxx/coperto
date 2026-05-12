import { Account, RpcProvider, constants } from "starknet";
import "dotenv/config";

function requireEnv(key: string): string {
  const val = process.env[key];
  if (!val) throw new Error(`Missing env var: ${key}`);
  return val;
}

export function getProvider(): RpcProvider {
  const network = process.env.NETWORK ?? "sepolia";
  const nodeUrl =
    network === "mainnet"
      ? "https://free-rpc.nethermind.io/mainnet-juno/"
      : "https://free-rpc.nethermind.io/sepolia-juno/";
  return new RpcProvider({ nodeUrl });
}

export function getAccount(): Account {
  const provider = getProvider();
  return new Account(
    provider,
    requireEnv("ACCOUNT_ADDRESS"),
    requireEnv("PRIVATE_KEY")
  );
}

export function getAddresses() {
  return {
    helper: requireEnv("COPERTO_HELPER"),
    clp: requireEnv("COPERTO_CLP"),
    pool: requireEnv("STRK20_POOL"),
    ekuboPositions: requireEnv("EKUBO_POSITIONS"),
    ekuboCore: requireEnv("EKUBO_CORE"),
  };
}
