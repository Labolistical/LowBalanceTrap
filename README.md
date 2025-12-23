# LowBalanceTrap 🪴

**A simple Drosera trap that monitors Ethereum addresses and triggers an alert when the balance drops below a threshold.**

---

## Features

* Deployable on **Hoodi Testnet**
* No constructor arguments needed
* Configurable **target address** and **balance threshold**
* Linked to a **Responder contract** to automatically handle low-balance events
* Fully deterministic `shouldRespond()` function with **rising-edge detection** to avoid repeated alerts
* Access-controlled responder to prevent spamming

---

## Contracts

1. **LowBalanceResponder.sol**

   * Receives alerts from the trap
   * Functions:

     * `respondWithLowBalance(address _target, uint256 _balance, string _reason)`
     * `setAuthorizedCaller(address)` → locks the trap/authorized caller
   * Emits event: `LowBalanceAlert(address indexed target, uint256 balance, string reason, uint256 blockNumber)`

2. **LowBalanceTrap.sol**

   * Monitors a target address balance
   * Functions:

     * `setTarget(address)`
     * `setThreshold(uint256)`
     * `setResponseContract(address)`
     * `collect()` → returns encoded `(target, balance)`
     * `shouldRespond(bytes[] calldata)` → deterministic, returns `(bool, payload)`

---

## Deployment

### 1. Deploy Responder

```bash
forge create src/LowBalanceResponder.sol:LowBalanceResponder \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY --broadcast
```

Copy the deployed address and set it in `.env`:

```bash
RESPONDER_ADDRESS=0x28AC1643F4A20Cd5033a7f328F14F6D47a25698f
```

---

### 2. Deploy Trap

```bash
forge create src/LowBalanceTrap.sol:LowBalanceTrap \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY --broadcast
```

Trap deployed at:
`0xF9B3dB31B9dBC28Ea12AEc4303E13dcc3c3A3159`

---

### 3. Configure Trap

```bash
cast send 0xF9B3dB31B9dBC28Ea12AEc4303E13dcc3c3A3159 "setTarget(address)" 0xTargetWallet --rpc-url $RPC_URL --private-key $PRIVATE_KEY

cast send 0xF9B3dB31B9dBC28Ea12AEc4303E13dcc3c3A3159 "setThreshold(uint256)" 10000000000000000 --rpc-url $RPC_URL --private-key $PRIVATE_KEY

cast send 0xF9B3dB31B9dBC28Ea12AEc4303E13dcc3c3A3159 "setResponseContract(address)" $RESPONDER_ADDRESS --rpc-url $RPC_URL --private-key $PRIVATE_KEY
```

---

### 4. Authorize Responder Caller

Use the **Drosera trap address** printed after `drosera apply`:

```bash
cast send $RESPONDER_ADDRESS "setAuthorizedCaller(address)" 0xF9B3dB31B9dBC28Ea12AEc4303E13dcc3c3A3159 \
  --rpc-url $RPC_URL --private-key $PRIVATE_KEY
```

---

## Testing

```bash
ENCODED=$(cast call 0xF9B3dB31B9dBC28Ea12AEc4303E13dcc3c3A3159 "collect()" --rpc-url $RPC_URL)

cast call 0xF9B3dB31B9dBC28Ea12AEc4303E13dcc3c3A3159 "shouldRespond(bytes[])" "[$ENCODED]" --rpc-url $RPC_URL
```

* Returns `(true, payload)` if balance < threshold
* Returns `(false, bytes(""))` if balance ≥ threshold

---

## Drosera Configuration

```toml
[traps.low_balance]
path = "out/LowBalanceTrap.sol/LowBalanceTrap.json"
response_contract = "0x28AC1643F4A20Cd5033a7f328F14F6D47a25698f"
response_function = "respondWithLowBalance(address,uint256,string)"
cooldown_period_blocks = 30
min_number_of_operators = 1
max_number_of_operators = 3

# Reduced sample size due to rising-edge logic
block_sample_size = 3

private_trap = true
whitelist = ["0xA7657Af26b7Cd3c90e85Ae6e8E0Ba90e9E642a9b"]
```

---

## Environment Variables

Create a `.env` file:

```bash
PRIVATE_KEY=your_private_key_here
RPC_URL=https://rpc.testnet.hoodi.xyz
RESPONDER_ADDRESS=0x28AC1643F4A20Cd5033a7f328F14F6D47a25698f
```

---

## References

* Drosera Hoodi: [https://github.com/Reiji4kt/Drosera-hoodi](https://github.com/Reiji4kt/Drosera-hoodi)
* Hoodi Faucet: [https://stakely.io/faucet/ethereum-hoodi-testnet-eth](https://stakely.io/faucet/ethereum-hoodi-testnet-eth)

---

