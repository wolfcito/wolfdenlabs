module wolf_den_labs::spray {
    use sui::coin::{Coin, destroy_zero, split, value};
    use sui::event;
    use sui::sui::SUI;

    #[error]
    const E_LENGTH_MISMATCH: vector<u8> =
        b"Recipients and amounts must contain the same number of elements";
    #[error]
    const E_EMPTY_RECIPIENTS: vector<u8> = b"Recipients array cannot be empty";
    #[error]
    const E_INCORRECT_FUNDS: vector<u8> = b"Provided coin value does not match total amount";

    #[ext(event)]
    public struct NativeDispersed has copy, drop, store {
        sender: address,
        recipients: vector<address>,
        amounts: vector<u64>,
        total_value: u64,
    }

    #[ext(event)]
    public struct TokenDispersed<phantom T> has copy, drop, store {
        sender: address,
        recipients: vector<address>,
        amounts: vector<u64>,
        total_value: u64,
    }

    public fun disperse_sui(
        coin: Coin<SUI>,
        recipients: vector<address>,
        amounts: vector<u64>,
        ctx: &mut sui::tx_context::TxContext,
    ) {
        disperse_coin_internal<SUI>(coin, recipients, amounts, ctx, true);
    }

    public fun disperse_coin<T>(
        coin: Coin<T>,
        recipients: vector<address>,
        amounts: vector<u64>,
        ctx: &mut sui::tx_context::TxContext,
    ) {
        disperse_coin_internal<T>(coin, recipients, amounts, ctx, false);
    }

    fun disperse_coin_internal<T>(
        coin: Coin<T>,
        recipients: vector<address>,
        amounts: vector<u64>,
        ctx: &mut sui::tx_context::TxContext,
        is_native: bool,
    ) {
        let total = validate_recipients(&recipients, &amounts);
        assert!(value(&coin) == total, E_INCORRECT_FUNDS);

        let mut working_coin = coin;
        let mut i = 0;
        let len = std::vector::length(&recipients);
        while (i < len) {
            let amount = *std::vector::borrow(&amounts, i);
            if (amount > 0) {
                let recipient = *std::vector::borrow(&recipients, i);
                let portion = split(&mut working_coin, amount, ctx);
                sui::transfer::public_transfer(portion, recipient);
            };
            i = i + 1;
        };

        destroy_zero(working_coin);

        if (is_native) {
            event::emit(NativeDispersed {
                sender: sui::tx_context::sender(ctx),
                recipients,
                amounts,
                total_value: total,
            });
        } else {
            event::emit(TokenDispersed<T> {
                sender: sui::tx_context::sender(ctx),
                recipients,
                amounts,
                total_value: total,
            });
        };
    }

    fun validate_recipients(
        recipients: &vector<address>,
        amounts: &vector<u64>,
    ): u64 {
        let len = std::vector::length(recipients);
        assert!(len == std::vector::length(amounts), E_LENGTH_MISMATCH);
        assert!(len > 0, E_EMPTY_RECIPIENTS);

        let mut total = 0;
        let mut i = 0;
        while (i < len) {
            total = total + *std::vector::borrow(amounts, i);
            i = i + 1;
        };
        total
    }
}
