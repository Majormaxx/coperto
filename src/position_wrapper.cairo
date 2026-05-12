use starknet::ContractAddress;
use crate::interfaces::i_ekubo::{PoolKey, Bounds};

#[derive(Drop, Serde, Copy, starknet::Store)]
pub struct PositionInfo {
    pub token0: ContractAddress,
    pub token1: ContractAddress,
    pub bounds_lower: i64,
    pub bounds_upper: i64,
    pub clp_supply: u128,
    pub active: bool,
}

#[starknet::interface]
pub trait ICopertoPositionWrapper<TContractState> {
    fn register(
        ref self: TContractState,
        position_id: u64,
        pool_key: PoolKey,
        bounds: Bounds,
        clp_supply: u128,
    );
    fn get(self: @TContractState, position_id: u64) -> PositionInfo;
    fn close(ref self: TContractState, position_id: u64) -> u128;
    fn controller(self: @TContractState) -> ContractAddress;
}

#[starknet::contract]
pub mod CopertoPositionWrapper {
    use starknet::{ContractAddress, get_caller_address};
    use crate::interfaces::i_ekubo::{PoolKey, Bounds};
    use super::{ICopertoPositionWrapper, PositionInfo};

    #[storage]
    struct Storage {
        controller: ContractAddress,
        positions: LegacyMap<u64, PositionInfo>,
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        PositionRegistered: PositionRegistered,
        PositionClosed: PositionClosed,
    }

    #[derive(Drop, starknet::Event)]
    pub struct PositionRegistered {
        pub position_id: u64,
        pub clp_supply: u128,
    }

    #[derive(Drop, starknet::Event)]
    pub struct PositionClosed {
        pub position_id: u64,
    }

    #[constructor]
    fn constructor(ref self: ContractState, controller: ContractAddress) {
        self.controller.write(controller);
    }

    #[abi(embed_v0)]
    impl CopertoPositionWrapperImpl of ICopertoPositionWrapper<ContractState> {
        fn register(
            ref self: ContractState,
            position_id: u64,
            pool_key: PoolKey,
            bounds: Bounds,
            clp_supply: u128,
        ) {
            self.assert_only_controller();
            assert(!self.positions.read(position_id).active, 'position exists');
            self
                .positions
                .write(
                    position_id,
                    PositionInfo {
                        token0: pool_key.token0,
                        token1: pool_key.token1,
                        bounds_lower: bounds.lower,
                        bounds_upper: bounds.upper,
                        clp_supply,
                        active: true,
                    },
                );
            self.emit(PositionRegistered { position_id, clp_supply });
        }

        fn get(self: @ContractState, position_id: u64) -> PositionInfo {
            let info = self.positions.read(position_id);
            assert(info.active, 'position not found');
            info
        }

        fn close(ref self: ContractState, position_id: u64) -> u128 {
            self.assert_only_controller();
            let mut info = self.positions.read(position_id);
            assert(info.active, 'position not found');
            let supply = info.clp_supply;
            info.active = false;
            info.clp_supply = 0;
            self.positions.write(position_id, info);
            self.emit(PositionClosed { position_id });
            supply
        }

        fn controller(self: @ContractState) -> ContractAddress {
            self.controller.read()
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn assert_only_controller(self: @ContractState) {
            assert(get_caller_address() == self.controller.read(), 'not controller');
        }
    }
}
