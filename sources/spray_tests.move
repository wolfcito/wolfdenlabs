#[test_only]
module wolf_den_labs::spray_tests {
    use sui::coin;
    use sui::coin::{Coin, TreasuryCap};
    use sui::test_scenario::{Self as ts, Scenario, TransactionEffects};
    use wolf_den_labs::spray;
    use wolf_den_labs::usdcw;

    const OWNER: address = @0xa;
    const RECIPIENT_1: address = @0xb;
    const RECIPIENT_2: address = @0xc;

    const E_EVENT_COUNT: u64 = 0;
    const E_RECIPIENT_ONE: u64 = 1;
    const E_RECIPIENT_TWO: u64 = 2;

    #[test]
    fun disperse_coin_splits_across_recipients() {
        let mut scenario = ts::begin(OWNER);
        init_usdcw(&mut scenario);

        let amount_one = 100;
        let amount_two = 250;
        let mut cap: TreasuryCap<usdcw::USDCW> = ts::take_from_sender(&scenario);
        let total = amount_one + amount_two;
        let coin = coin::mint(&mut cap, total, ts::ctx(&mut scenario));
        sui::transfer::public_transfer(cap, OWNER);

        spray::disperse_coin<usdcw::USDCW>(
            coin,
            vector[RECIPIENT_1, RECIPIENT_2],
            vector[amount_one, amount_two],
            ts::ctx(&mut scenario),
        );

        let effects: TransactionEffects = ts::next_tx(&mut scenario, OWNER);
        assert!(ts::num_user_events(&effects) == 1, E_EVENT_COUNT);

        let coin_one: Coin<usdcw::USDCW> = ts::take_from_address(&scenario, RECIPIENT_1);
        assert!(coin::value(&coin_one) == amount_one, E_RECIPIENT_ONE);
        sui::transfer::public_transfer(coin_one, RECIPIENT_1);

        let coin_two: Coin<usdcw::USDCW> = ts::take_from_address(&scenario, RECIPIENT_2);
        assert!(coin::value(&coin_two) == amount_two, E_RECIPIENT_TWO);
        sui::transfer::public_transfer(coin_two, RECIPIENT_2);

        ts::end(scenario);
    }

    #[test]
    #[expected_failure]
    fun disperse_coin_rejects_length_mismatch() {
        let mut scenario = ts::begin(OWNER);
        init_usdcw(&mut scenario);

        let mut cap: TreasuryCap<usdcw::USDCW> = ts::take_from_sender(&scenario);
        let coin = coin::mint(&mut cap, 10, ts::ctx(&mut scenario));
        sui::transfer::public_transfer(cap, OWNER);

        spray::disperse_coin<usdcw::USDCW>(
            coin,
            vector[RECIPIENT_1, RECIPIENT_2],
            vector[10],
            ts::ctx(&mut scenario),
        );

        ts::end(scenario);
    }

    #[test]
    #[expected_failure]
    fun disperse_coin_rejects_insufficient_total() {
        let mut scenario = ts::begin(OWNER);
        init_usdcw(&mut scenario);

        let mut cap: TreasuryCap<usdcw::USDCW> = ts::take_from_sender(&scenario);
        let coin = coin::mint(&mut cap, 100, ts::ctx(&mut scenario));
        sui::transfer::public_transfer(cap, OWNER);

        spray::disperse_coin<usdcw::USDCW>(
            coin,
            vector[RECIPIENT_1, RECIPIENT_2],
            vector[80, 40],
            ts::ctx(&mut scenario),
        );

        ts::end(scenario);
    }

    #[test]
    #[expected_failure]
    fun disperse_coin_rejects_excess_total() {
        let mut scenario = ts::begin(OWNER);
        init_usdcw(&mut scenario);

        let mut cap: TreasuryCap<usdcw::USDCW> = ts::take_from_sender(&scenario);
        let coin = coin::mint(&mut cap, 150, ts::ctx(&mut scenario));
        sui::transfer::public_transfer(cap, OWNER);

        spray::disperse_coin<usdcw::USDCW>(
            coin,
            vector[RECIPIENT_1, RECIPIENT_2],
            vector[50, 50],
            ts::ctx(&mut scenario),
        );

        ts::end(scenario);
    }

    fun init_usdcw(scenario: &mut Scenario) {
        let treasury_cap = usdcw::init_for_testing(ts::ctx(scenario));
        sui::transfer::public_transfer(treasury_cap, OWNER);
        ts::next_tx(scenario, OWNER);
    }
}
