// Integration tests for CopertoHelper.
// These run against a forked Sepolia environment once contract addresses are known.
//
// Run with:
//   snforge test --fork-url https://free-rpc.nethermind.io/sepolia-juno/

use snforge_std::{declare, ContractClassTrait, DeclareResultTrait};
use starknet::ContractAddress;
use coperto::helper::{ICopertoHelperDispatcher, ICopertoHelperDispatcherTrait};

// Sepolia addresses — update after deployment
const STRK20_POOL: felt252 = 0x0; // TODO: set after STRK20 deploys to Sepolia
const EKUBO_POSITIONS_SEPOLIA: felt252 =
    0x06a2aee84bb0ed5dded4384ddd0e40e9c1372b818668375ab8e3ec08807417e5;

fn deploy_helper(
    pool: ContractAddress,
    ekubo_positions: ContractAddress,
    clp_token: ContractAddress,
    position_wrapper: ContractAddress,
) -> ContractAddress {
    let contract = declare("CopertoHelper").unwrap().contract_class();
    let mut calldata = ArrayTrait::new();
    pool.serialize(ref calldata);
    ekubo_positions.serialize(ref calldata);
    clp_token.serialize(ref calldata);
    position_wrapper.serialize(ref calldata);
    let (address, _) = contract.deploy(@calldata).unwrap();
    address
}

#[test]
fn test_helper_addresses_stored() {
    let pool: ContractAddress = 'pool'.try_into().unwrap();
    let ekubo: ContractAddress = EKUBO_POSITIONS_SEPOLIA.try_into().unwrap();
    let clp: ContractAddress = 'clp'.try_into().unwrap();
    let wrapper: ContractAddress = 'wrapper'.try_into().unwrap();

    let addr = deploy_helper(pool, ekubo, clp, wrapper);
    let helper = ICopertoHelperDispatcher { contract_address: addr };

    assert(helper.pool() == pool, 'wrong pool');
    assert(helper.ekubo_positions() == ekubo, 'wrong ekubo');
    assert(helper.clp_token() == clp, 'wrong clp');
    assert(helper.position_wrapper() == wrapper, 'wrong wrapper');
}

// Fork tests — require --fork-url flag and real contract addresses
// #[test]
// #[fork("sepolia")]
// fn test_add_liquidity_fork() { ... }
