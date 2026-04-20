# `StrategyController._rebase` PoC harness

This is a project deploys the same `StrategyController` / `Strategy` / `AssetsVault` shape as your scoped StakeStone code and calls **`rebaseStrategies`** on a controlled fixture.

## Install

```bash
forge install foundry-rs/forge-std --no-commit
forge install OpenZeppelin/openzeppelin-contracts@v4.9.6 --no-commit
```

## Run tests

```bash
forge test -vvv
```

Expected: `test_rebase_mixed_withdraw_and_deposit` and `test_rebase_with_assets_pull_in` pass.

## Optional: slot-write model (no Foundry)

```bash
python scripts/simulate_diff_slots.py
```

Expected exit code `0` and a message that **no slot is written twice** for exhaustive `w`/`d`/`e` patterns up to `n = 12`.

### Reason

The original narrative (“when `tail == 0`, further deposits overwrite `diffs[0]`”) would require **two deposit writes to the same index** in a **single** `_rebase` loop. Under the controller’s model—**exactly one pass per strategy**, each classified at most once as withdraw / deposit / neither—the discrete simulation suggests **that double-write is not reachable** on the code as written.


