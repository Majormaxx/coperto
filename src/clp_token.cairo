use starknet::ContractAddress;

#[starknet::interface]
pub trait ICopertoLP<TContractState> {
    fn mint(ref self: TContractState, recipient: ContractAddress, amount: u256);
    fn burn(ref self: TContractState, account: ContractAddress, amount: u256);
    fn minter(self: @TContractState) -> ContractAddress;
    fn transfer_minter(ref self: TContractState, new_minter: ContractAddress);
}

#[starknet::contract]
pub mod CopertoLP {
    use openzeppelin::token::erc20::{ERC20Component, ERC20HooksEmptyImpl};
    use starknet::{ContractAddress, get_caller_address};
    use super::ICopertoLP;

    component!(path: ERC20Component, storage: erc20, event: ERC20Event);

    #[abi(embed_v0)]
    impl ERC20Impl = ERC20Component::ERC20Impl<ContractState>;
    #[abi(embed_v0)]
    impl ERC20MetadataImpl = ERC20Component::ERC20MetadataImpl<ContractState>;
    impl ERC20InternalImpl = ERC20Component::InternalImpl<ContractState>;

    #[storage]
    struct Storage {
        #[substorage(v0)]
        erc20: ERC20Component::Storage,
        minter: ContractAddress,
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        #[flat]
        ERC20Event: ERC20Component::Event,
        MinterTransferred: MinterTransferred,
    }

    #[derive(Drop, starknet::Event)]
    pub struct MinterTransferred {
        pub previous: ContractAddress,
        pub new: ContractAddress,
    }

    #[constructor]
    fn constructor(ref self: ContractState, minter: ContractAddress) {
        self.erc20.initializer("Coperto LP", "cLP");
        self.minter.write(minter);
    }

    #[abi(embed_v0)]
    impl CopertoLPImpl of ICopertoLP<ContractState> {
        fn mint(ref self: ContractState, recipient: ContractAddress, amount: u256) {
            self.assert_only_minter();
            self.erc20.mint(recipient, amount);
        }

        fn burn(ref self: ContractState, account: ContractAddress, amount: u256) {
            self.assert_only_minter();
            self.erc20.burn(account, amount);
        }

        fn minter(self: @ContractState) -> ContractAddress {
            self.minter.read()
        }

        fn transfer_minter(ref self: ContractState, new_minter: ContractAddress) {
            self.assert_only_minter();
            let previous = self.minter.read();
            self.minter.write(new_minter);
            self.emit(MinterTransferred { previous, new: new_minter });
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn assert_only_minter(self: @ContractState) {
            assert(get_caller_address() == self.minter.read(), 'not minter');
        }
    }
}
