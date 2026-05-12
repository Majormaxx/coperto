// Ekubo V3 interface types and traits.
// Verify exact signatures against: https://github.com/EkuboProtocol/abis
use starknet::ContractAddress;

#[derive(Drop, Serde, Copy, starknet::Store)]
pub struct PoolKey {
    pub token0: ContractAddress,
    pub token1: ContractAddress,
    pub fee: u128,
    pub tick_spacing: u128,
    pub extension: ContractAddress,
}

#[derive(Drop, Serde, Copy, starknet::Store)]
pub struct Bounds {
    pub lower: i64,
    pub upper: i64,
}

#[derive(Drop, Serde, Copy)]
pub struct MintResult {
    pub id: u64,
    pub liquidity: u128,
    pub amount0: u256,
    pub amount1: u256,
}

#[starknet::interface]
pub trait IEkuboPositions<TContractState> {
    fn mint_and_add_liquidity(
        ref self: TContractState,
        pool_key: PoolKey,
        bounds: Bounds,
        min_liquidity: u128,
    ) -> MintResult;

    fn withdraw_and_burn(
        ref self: TContractState,
        id: u64,
        bounds: Bounds,
        liquidity: u128,
        min_token0: u256,
        min_token1: u256,
    ) -> (u256, u256);

    fn get_token_info(
        self: @TContractState, id: u64,
    ) -> (ContractAddress, ContractAddress);
}
