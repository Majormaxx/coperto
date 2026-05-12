// STRK20 privacy pool interface — external-facing functions callable by helper contracts.
// Address on Sepolia: TBD (update once STRK20 deploys to testnet)
use starknet::ContractAddress;

#[starknet::interface]
pub trait IStrk20Pool<TContractState> {
    // Called by a helper contract to fill an open note after an external operation.
    // Verifies caller matches the depositor address stored in the open note.
    fn open_note_deposit(
        ref self: TContractState,
        note_id: felt252,
        amount: u128,
        token: ContractAddress,
    );
}
