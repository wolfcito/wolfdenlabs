module wolf_den_labs::usdcw {
    use sui::coin;
    use sui::coin::{Coin, TreasuryCap};

    /// Marker type for the wrapped USDC demo coin.
    public struct USDCW has drop {}

    /// Package initializer. Creates the USDCW currency with 6 decimals and
    /// transfers its treasury capability to the publisher.
    #[allow(deprecated_usage)]
    fun init(witness: USDCW, ctx: &mut sui::tx_context::TxContext) {
        let (treasury_cap, metadata) = coin::create_currency<USDCW>(
            witness,
            6,
            b"USDCW",
            b"USDC Wrapped Demo",
            b"Test token to exercise Spray disperse_coin",
            std::option::none(),
            ctx,
        );

        sui::transfer::public_freeze_object(metadata);
        sui::transfer::public_transfer(treasury_cap, sui::tx_context::sender(ctx));
    }

    /// Test helper that returns the treasury cap without transferring it.
    #[test_only]
    #[allow(deprecated_usage)]
    public fun init_for_testing(ctx: &mut sui::tx_context::TxContext): TreasuryCap<USDCW> {
        let (treasury_cap, metadata) = coin::create_currency<USDCW>(
            USDCW {},
            6,
            b"USDCW",
            b"USDC Wrapped Demo",
            b"Test token to exercise Spray disperse_coin",
            std::option::none(),
            ctx,
        );
        sui::transfer::public_freeze_object(metadata);
        treasury_cap
    }

    /// Mint `amount` of USDCW to `recipient`.
    public fun mint(
        cap: &mut TreasuryCap<USDCW>,
        amount: u64,
        recipient: address,
        ctx: &mut sui::tx_context::TxContext,
    ) {
        coin::mint_and_transfer(cap, amount, recipient, ctx);
    }

    /// Convenience helper to mint to the transaction sender.
    public fun mint_to_sender(
        cap: &mut TreasuryCap<USDCW>,
        amount: u64,
        ctx: &mut sui::tx_context::TxContext,
    ) {
        coin::mint_and_transfer(cap, amount, sui::tx_context::sender(ctx), ctx);
    }

    /// Burn a coin that is no longer needed.
    public fun burn(cap: &mut TreasuryCap<USDCW>, coin: Coin<USDCW>) {
        coin::burn(cap, coin);
    }
}
