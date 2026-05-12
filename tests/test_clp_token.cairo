use snforge_std::{declare, ContractClassTrait, DeclareResultTrait, start_cheat_caller_address, stop_cheat_caller_address};
use starknet::ContractAddress;
use coperto::clp_token::{ICopertoLPDispatcher, ICopertoLPDispatcherTrait};
use openzeppelin::token::erc20::interface::{IERC20Dispatcher, IERC20DispatcherTrait};

fn deploy_clp(minter: ContractAddress) -> ContractAddress {
    let contract = declare("CopertoLP").unwrap().contract_class();
    let mut calldata = ArrayTrait::new();
    minter.serialize(ref calldata);
    let (address, _) = contract.deploy(@calldata).unwrap();
    address
}

#[test]
fn test_mint_and_burn() {
    let minter: ContractAddress = 'minter'.try_into().unwrap();
    let user: ContractAddress = 'user'.try_into().unwrap();
    let addr = deploy_clp(minter);
    let clp = ICopertoLPDispatcher { contract_address: addr };
    let erc20 = IERC20Dispatcher { contract_address: addr };

    start_cheat_caller_address(addr, minter);
    clp.mint(user, 1000_u256);
    stop_cheat_caller_address(addr);

    assert(erc20.balance_of(user) == 1000_u256, 'wrong balance after mint');

    start_cheat_caller_address(addr, minter);
    clp.burn(user, 500_u256);
    stop_cheat_caller_address(addr);

    assert(erc20.balance_of(user) == 500_u256, 'wrong balance after burn');
}

#[test]
#[should_panic(expected: ('not minter',))]
fn test_mint_only_minter() {
    let minter: ContractAddress = 'minter'.try_into().unwrap();
    let attacker: ContractAddress = 'attacker'.try_into().unwrap();
    let addr = deploy_clp(minter);
    let clp = ICopertoLPDispatcher { contract_address: addr };

    start_cheat_caller_address(addr, attacker);
    clp.mint(attacker, 1000_u256);
}

#[test]
fn test_transfer_minter() {
    let minter: ContractAddress = 'minter'.try_into().unwrap();
    let new_minter: ContractAddress = 'new_minter'.try_into().unwrap();
    let addr = deploy_clp(minter);
    let clp = ICopertoLPDispatcher { contract_address: addr };

    start_cheat_caller_address(addr, minter);
    clp.transfer_minter(new_minter);
    stop_cheat_caller_address(addr);

    assert(clp.minter() == new_minter, 'minter not updated');
}
