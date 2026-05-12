# Coperto

Privacy-shielded liquidity provision on [Ekubo](https://ekubo.org) using [STRK20](https://strk20.starknet.io).

Coperto lets LPs provide concentrated liquidity on Ekubo without exposing their identity on-chain. Competing LPs cannot attribute a position to a specific wallet, trace rebalances, or copy strategies tied to a known address.

---

## How It Works

STRK20 is a privacy layer on Starknet where assets are held as encrypted notes — the owner is hidden, the amount is not. This is the tradeoff that makes it composable with public AMMs like Ekubo.

Coperto sits between the STRK20 pool and Ekubo as a helper contract:

**Deposit (shield → LP)**

```
1. User spends shielded tokenA and tokenB notes
2. Tokens are withdrawn to CopertoHelper
3. CopertoHelper provisions liquidity on Ekubo
4. Ekubo position NFT is held by CopertoHelper
5. cLP receipt tokens are minted and deposited back
   into the user's private note — amount visible, owner hidden
```

**Withdrawal (LP → unshield)**

```
1. User spends their cLP note
2. cLP is sent to CopertoHelper
3. CopertoHelper removes liquidity from Ekubo
4. Returned tokenA and tokenB are deposited back
   into the user's private notes
```

The LP position exists on Ekubo — public state shows liquidity in a range. The link between that position and any wallet is hidden.

### Contracts

| Contract | Role |
|---|---|
| `CopertoHelper` | Bridge between STRK20 pool and Ekubo. Holds position NFTs on behalf of users. |
| `CopertoPositionWrapper` | Tracks position NFT → cLP supply mapping. |
| `CopertoLP` (cLP) | ERC-20 receipt token representing a shielded LP position. |

### Deployments

| Network | CopertoHelper | CopertoLP | Status |
|---|---|---|---|
| Starknet Sepolia | — | — | In development |
| Starknet Mainnet | — | — | Pending |

---

## Stack

- **Cairo 2.16** — smart contracts
- **Scarb 2.16** — build toolchain
- **Starknet Foundry** — testing and deployment
- **OpenZeppelin Cairo 0.19.0** — ERC-20 components
- **Ekubo V3** — underlying AMM
- **STRK20** — privacy layer
- **TypeScript + starknet.js** — CLI

---

## Getting Started

### Prerequisites

```bash
# Install Starkup (Cairo + Scarb + Starknet Foundry)
curl --proto '=https' --tlsv1.2 -sSf https://sh.starkup.sh | sh

# Verify
scarb --version      # 2.16.x
snforge --version    # 0.58.x
sncast --version     # 0.58.x

# Node 20+ for CLI
node --version
```

### Build Contracts

```bash
git clone https://github.com/Majormaxx/coperto.git
cd coperto
scarb build
```

### Run Tests

```bash
snforge test
```

### Set Up Sepolia Account

```bash
sncast account create --network=sepolia --name=coperto-dev
# Fund from https://starknet-faucet.vercel.app/
sncast account deploy --network=sepolia --name=coperto-dev
```

---

## CLI

The `cli/` directory contains a TypeScript CLI for interacting with Coperto on Sepolia or Mainnet.

```bash
cd cli
npm install
cp .env.example .env   # add your keys
```

### Commands

```bash
# Register your viewing key with the STRK20 pool (one-time)
npx coperto setup

# Shield tokens and open a position
npx coperto deposit \
  --token-a 0x...ETH \
  --token-b 0x...USDC \
  --amount-a 0.01 \
  --amount-b 25 \
  --tick-lower -1000 \
  --tick-upper 1000

# Check open positions
npx coperto status

# Close position and unshield tokens
npx coperto withdraw --all
```

---

## Project Structure

```
coperto/
├── Scarb.toml
├── src/
│   ├── lib.cairo
│   ├── helper.cairo              # CopertoHelper
│   ├── position_wrapper.cairo    # Position NFT tracker
│   ├── clp_token.cairo           # cLP ERC-20
│   └── interfaces/
│       ├── i_ekubo.cairo         # Ekubo Core interface
│       └── i_strk20_pool.cairo   # STRK20 pool interface
├── tests/
│   ├── test_helper.cairo
│   └── test_clp_token.cairo
├── cli/
│   ├── package.json
│   └── src/
│       ├── index.ts
│       └── commands/
└── docs/
```

### Running a Local Devnet

```bash
# Install starknet-devnet
cargo install starknet-devnet

# Start with Sepolia fork
starknet-devnet --fork-network sepolia --port 5050

# Run fork tests
snforge test --fork-url http://localhost:5050
```

---

## Security

- **Amount visibility**: cLP receipt amounts are stored in plaintext in open notes. Position size is visible on-chain; wallet identity is not.
- **Channel creation**: The first interaction with a new recipient address reveals that address on-chain. Subsequent activity through the same channel reveals nothing additional.
- **Privacy maturity**: STRK20 currently provides de facto privacy (computationally infeasible to break). Formal ZK guarantees are in a future protocol upgrade.
- **Audit status**: Unaudited. Do not use with significant funds on mainnet.

---

## References

- [STRK20](https://strk20.starknet.io)
- [Ekubo Protocol Docs](https://docs.ekubo.org)
- [Ekubo V3 Contracts](https://github.com/EkuboProtocol/starknet-contracts)
- [Starknet Foundry](https://foundry-rs.github.io/starknet-foundry/)
- [Cairo Book](https://book.cairo-lang.org)

---

## License

MIT
