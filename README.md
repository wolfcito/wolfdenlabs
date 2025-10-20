# Spray Module Overview

Este paquete Move expone el módulo `wolf_den_labs::spray`, pensado para dispersar fondos (SUI u otro `Coin<T>`) entre múltiples destinatarios en una sola transacción.

## Eventos
- `NativeDispersed`: emitido cuando se distribuye `Coin<SUI>`.
- `TokenDispersed<T>`: emitido al dispersar cualquier otro `Coin<T>`; incluye un parámetro fantasma para preservar el tipo.

Cada evento registra al remitente, la lista de destinatarios, los montos enviados y el valor total transferido.

## API principal
```move
public fun disperse_sui(
    coin: Coin<SUI>,
    recipients: vector<address>,
    amounts: vector<u64>,
    ctx: &mut TxContext
)
```
Divide un `Coin<SUI>` en porciones que coinciden con `amounts` y las transfiere a las direcciones en `recipients`.

```move
public fun disperse_coin<T>(
    coin: Coin<T>,
    recipients: vector<address>,
    amounts: vector<u64>,
    ctx: &mut TxContext
)
```
Versión genérica que funciona con cualquier `Coin<T>`.

Ambas funciones validan que `recipients` y `amounts` tengan la misma longitud, que no estén vacíos y que la suma de `amounts` coincida exactamente con el valor del `Coin` entregado.

## Detalles internos
- `disperse_coin_internal` (privada) implementa la lógica compartida:
  - Calcula el total esperado mediante `validate_recipients`.
  - Hace `split` del `Coin` original para cada monto y transfiere las partes con `sui::transfer::public_transfer`.
  - Destruye cualquier remanente con `destroy_zero` para evitar dejar monedas vacías.
  - Emite el evento correspondiente.
- `validate_recipients` asegura la coherencia de tamaños y devuelve la suma de montos.

## Uso rápido
1. Obtén un `Coin<T>` con el valor total a repartir.
2. Prepara dos vectores paralelos (`recipients` y `amounts`).
3. Llama a `disperse_sui` o `disperse_coin<T>` en una transacción Move.
4. Verifica el evento emitido para auditar la operación.
