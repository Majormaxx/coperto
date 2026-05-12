use starknet::ContractAddress;
use crate::interfaces::i_ekubo::{PoolKey, Bounds};

#[starknet::interface]
pub trait ICopertoHelper<TContractState> {
    fn add_liquidity(
        ref self: TContractState,
        pool_key: PoolKey,
        bounds: Bounds,
        min_liquidity: u128,
        note_id: felt252,
        token0: ContractAddress,
        token1: ContractAddress,
        amount0: u256,
        amount1: u256,
    );

    fn remove_liquidity(
        ref self: TContractState,
        position_id: u64,
        liquidity: u128,
        min_amount0: u256,
        min_amount1: u256,
        note_id0: felt252,
        note_id1: felt252,
    );

    fn pool(self: @TContractState) -> ContractAddress;
    fn ekubo_positions(self: @TContractState) -> ContractAddress;
    fn clp_token(self: @TContractState) -> ContractAddress;
    fn position_wrapper(self: @TContractState) -> ContractAddress;
}

#[starknet::contract]
pub mod CopertoHelper {
    use openzeppelin::token::erc20::interface::{IERC20Dispatcher, IERC20DispatcherTrait};
    use starknet::{ContractAddress, get_caller_address, get_contract_address};
    use crate::interfaces::i_ekubo::{
        IEkuboPositionsDispatcher, IEkuboPositionsDispatcherTrait, PoolKey, Bounds,
    };
    use crate::interfaces::i_strk20_pool::{IStrk20PoolDispatcher, IStrk20PoolDispatcherTrait};
    use crate::clp_token::{ICopertoLPDispatcher, ICopertoLPDispatcherTrait};
    use crate::position_wrapper::{
        ICopertoPositionWrapperDispatcher, ICopertoPositionWrapperDispatcherTrait,
    };
    use super::ICopertoHelper;

    #[storage]
    struct Storage {
        pool: ContractAddress,
        ekubo_positions: ContractAddress,
        clp_token: ContractAddress,
        position_wrapper: ContractAddress,
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        LiquidityAdded: LiquidityAdded,
        LiquidityRemoved: LiquidityRemoved,
    }

    #[derive(Drop, starknet::Event)]
    pub struct LiquidityAdded {
        pub position_id: u64,
        pub liquidity: u128,
        pub clp_minted: u256,
        pub note_id: felt252,
    }

    #[derive(Drop, starknet::Event)]
    pub struct LiquidityRemoved {
        pub position_id: u64,
        pub amount0: u256,
        pub amount1: u256,
    }

    #[constructor]
    fn constructor(
        ref self: ContractState,
        pool: ContractAddress,
        ekubo_positions: ContractAddress,
        clp_token: ContractAddress,
        position_wrapper: ContractAddress,
    ) {
        self.pool.write(pool);
        self.ekubo_positions.write(ekubo_positions);
        self.clp_token.write(clp_token);
        self.position_wrapper.write(position_wrapper);
    }

    #[abi(embed_v0)]
    impl CopertoHelperImpl of ICopertoHelper<ContractState> {
        fn add_liquidity(
            ref self: ContractState,
            pool_key: PoolKey,
            bounds: Bounds,
            min_liquidity: u128,
            note_id: felt252,
            token0: ContractAddress,
            token1: ContractAddress,
            amount0: u256,
            amount1: u256,
        ) {
            self.assert_only_pool();

            let ekubo = IEkuboPositionsDispatcher {
                contract_address: self.ekubo_positions.read(),
            };
            let clp = ICopertoLPDispatcher { contract_address: self.clp_token.read() };
            let wrapper = ICopertoPositionWrapperDispatcher {
                contract_address: self.position_wrapper.read(),
            };
            let strk20 = IStrk20PoolDispatcher { contract_address: self.pool.read() };
            let me = get_contract_address();

            // approve Ekubo to pull tokens from this contract
            IERC20Dispatcher { contract_address: token0 }.approve(ekubo.contract_address, amount0);
            IERC20Dispatcher { contract_address: token1 }.approve(ekubo.contract_address, amount1);

            // add liquidity — Ekubo pulls tokens and mints position NFT to caller
            let result = ekubo.mint_and_add_liquidity(pool_key, bounds, min_liquidity);

            // mint cLP 1:1 with liquidity units
            let clp_amount: u256 = result.liquidity.into();
            clp.mint(me, clp_amount);

            // record position
            wrapper.register(result.id, pool_key, bounds, result.liquidity);

            // approve pool to pull cLP for open note deposit
            IERC20Dispatcher { contract_address: self.clp_token.read() }
                .approve(self.pool.read(), clp_amount);

            // fill the user's open note with the cLP receipt
            strk20.open_note_deposit(note_id, result.liquidity, self.clp_token.read());

            self
                .emit(
                    LiquidityAdded {
                        position_id: result.id,
                        liquidity: result.liquidity,
                        clp_minted: clp_amount,
                        note_id,
                    },
                );
        }

        fn remove_liquidity(
            ref self: ContractState,
            position_id: u64,
            liquidity: u128,
            min_amount0: u256,
            min_amount1: u256,
            note_id0: felt252,
            note_id1: felt252,
        ) {
            self.assert_only_pool();

            let wrapper = ICopertoPositionWrapperDispatcher {
                contract_address: self.position_wrapper.read(),
            };
            let info = wrapper.get(position_id);
            let bounds = Bounds { lower: info.bounds_lower, upper: info.bounds_upper };

            let ekubo = IEkuboPositionsDispatcher {
                contract_address: self.ekubo_positions.read(),
            };
            let clp = ICopertoLPDispatcher { contract_address: self.clp_token.read() };
            let strk20 = IStrk20PoolDispatcher { contract_address: self.pool.read() };
            let me = get_contract_address();

            // burn cLP (was sent here by the Withdraw action)
            clp.burn(me, liquidity.into());

            // remove liquidity from Ekubo
            let (amount0, amount1) = ekubo
                .withdraw_and_burn(position_id, bounds, liquidity, min_amount0, min_amount1);

            // close position record
            wrapper.close(position_id);

            // deposit returned tokens into user's open notes
            IERC20Dispatcher { contract_address: info.token0 }
                .approve(self.pool.read(), amount0);
            IERC20Dispatcher { contract_address: info.token1 }
                .approve(self.pool.read(), amount1);

            strk20.open_note_deposit(note_id0, amount0.try_into().unwrap(), info.token0);
            strk20.open_note_deposit(note_id1, amount1.try_into().unwrap(), info.token1);

            self.emit(LiquidityRemoved { position_id, amount0, amount1 });
        }

        fn pool(self: @ContractState) -> ContractAddress {
            self.pool.read()
        }

        fn ekubo_positions(self: @ContractState) -> ContractAddress {
            self.ekubo_positions.read()
        }

        fn clp_token(self: @ContractState) -> ContractAddress {
            self.clp_token.read()
        }

        fn position_wrapper(self: @ContractState) -> ContractAddress {
            self.position_wrapper.read()
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn assert_only_pool(self: @ContractState) {
            assert(get_caller_address() == self.pool.read(), 'only pool');
        }
    }
}
