
---

# LowBalanceTrap 🪴

**A simple Drosera trap that monitors Ethereum addresses and triggers an alert when the balance drops below a threshold.**

---

## Features

* Deployable on **Hoodi Testnet**
* No constructor arguments needed
* Configurable **target address** and **balance threshold**
* Linked to a **Responder contract** to automatically handle low-balance events
* Fully deterministic `shouldRespond()` function

---

## Contracts

1. **LowBalanceResponder.sol**

   * Receives alerts from the trap
   * Function: `respondWithLowBalance(address _target, uint256 _balance, string _reason)`

2. **LowBalanceTrap.sol**

   * Monitors a target address balance
   * Functions:

     * `setTarget(address)`
     * `setThreshold(uint256)`
     * `setResponseContract(address)`
     * `collect()` → returns encoded `(target, balance)`
     * `shouldRespond(bytes[] calldata)` → returns `(bool, payload)`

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
RESPONDER_ADDRESS=0xYourResponderAddress
```

---

### 2. Deploy Trap

```bash
forge create src/LowBalanceTrap.sol:LowBalanceTrap \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY --broadcast
```

Copy the trap address.

---

### 3. Configure Trap

```bash
cast send <TRAP_ADDRESS> "setTarget(address)" 0xTargetWallet --rpc-url $RPC_URL --private-key $PRIVATE_KEY

cast send <TRAP_ADDRESS> "setThreshold(uint256)" 10000000000000000 --rpc-url $RPC_URL --private-key $PRIVATE_KEY

cast send <TRAP_ADDRESS> "setResponseContract(address)" $RESPONDER_ADDRESS --rpc-url $RPC_URL --private-key $PRIVATE_KEY
```

---

## Testing

```bash
ENCODED=$(cast call <TRAP_ADDRESS> "collect()" --rpc-url $RPC_URL)

cast call <TRAP_ADDRESS> "shouldRespond(bytes[])" "[$ENCODED]" --rpc-url $RPC_URL
```

* Returns `(true, payload)` if balance < threshold
* Returns `(false, bytes(""))` if balance ≥ threshold

---

## Drosera Configuration

Add this to your `drosera.toml`:

```toml
[traps.low_balance]
path = "out/LowBalanceTrap.sol/LowBalanceTrap.json"
response_contract = "<RESPONDER_ADDRESS>"
response_function = "respondWithLowBalance(address,uint256,string)"
cooldown_period_blocks = 30
min_number_of_operators = 1
max_number_of_operators = 3
block_sample_size = 20
private_trap = true
whitelist = ["<YOUR_WALLET_ADDRESS>"]
```

---

## Environment Variables

Create a `.env` file:

```bash
PRIVATE_KEY=your_private_key_here
RPC_URL=https://rpc.testnet.hoodi.xyz
RESPONDER_ADDRESS=<deployed_responder_address>
```

---

## References

* Drosera Hoodi: [https://github.com/Reiji4kt/Drosera-hoodi](https://github.com/Reiji4kt/Drosera-hoodi)
* Hoodi Faucet: [https://stakely.io/faucet/ethereum-hoodi-testnet-eth](https://stakely.io/faucet/ethereum-hoodi-testnet-eth)

---
