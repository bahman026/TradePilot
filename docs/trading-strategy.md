# TradePilot Recommended Trading Algorithm

## 1. Overview

This is the recommended, implementation ready version of the trend following strategy
for the CoinEx trading bot. It keeps the original idea (trend + momentum + risk control)
but removes the vague parts so every rule can be coded and backtested.

Goal: a stable, testable system. Not a profit guarantee.

---

## 2. Required Decisions (set these before coding)

These were missing in the first draft and must be fixed values:

| Setting | Recommended start value | Why |
| --- | --- | --- |
| Exchange | CoinEx (chosen) | Bot connects to the CoinEx API for data and orders |
| Timeframe | 1h candles | Forgiving for a first bot, EMA 200 stays meaningful |
| Trading pair | One pair first (example BTC/USDT) | Optimize per coin, do not run all at once |
| Max trades per day | 3 | Prevents overtrading |
| Cooldown after a closed trade | 2 candles (2 hours on 1h) | Avoids instant re entry |
| Mode | Backtest first, then paper, then live | Safety |

---

## 3. Indicators

All indicators are calculated on the chosen timeframe (1h).

### 3.1 EMA 200 (Trend Filter)
- If price > EMA 200, only BUY signals are allowed.
- If price < EMA 200, no BUY. Stay flat.

### 3.2 RSI (14 periods)
- RSI < 30: oversold zone.
- RSI 30 to 45: recovery zone, watch for entry.
- RSI > 70: overbought, no buying.

### 3.3 MACD (12, 26, 9)
- Bullish signal when MACD line crosses above the signal line.

### 3.4 Volume Filter
- Trade only if current volume is higher than the 20 period average volume.

---

## 4. Entry Rule (BUY) with concrete definitions

Open a BUY only if ALL of these are true on the last closed candle:

1. Price is above EMA 200.
2. RSI recovery confirmed:
   - RSI was below 45 within the last 3 candles, AND
   - current RSI is greater than the previous candle RSI (moving up).
3. MACD bullish crossover happened on the last closed candle.
4. Current volume is above the 20 period average volume.
5. Risk checks pass (see section 6).

If any condition is false: HOLD. Do nothing.

---

## 5. Exit Rules

For each open trade, set both targets at entry time.

### Take Profit
- Close when profit reaches +3% from entry price.

### Stop Loss
- Close when loss reaches -1.5% from entry price.

### Risk / Reward
- Fixed 1:2 ratio (risk 1.5%, target 3%).

Note for backtesting: fixed percent targets behave differently in low and high
volatility weeks. Compare results against an ATR based version later (see section 9).

---

## 6. Risk Management

- Risk only 1% of total capital per trade.
- Position size is calculated from the stop loss distance, not a fixed amount.
- Never open a new trade if max trades per day is reached.
- Respect the cooldown after a closed trade.
- Always place a stop loss with every trade.
- Never put all capital into one trade.

Position size formula:

```
risk_amount   = total_capital * 0.01
stop_distance = entry_price * 0.015
position_size = risk_amount / stop_distance
```

---

## 7. Strategy Flow

1. Fetch latest candles from CoinEx (price, volume).
2. Calculate indicators (EMA 200, RSI, MACD, Volume average).
3. Trend filter: is price above EMA 200?
4. Check all entry conditions (section 4).
5. Check risk limits (daily count, cooldown, capital).
6. If all valid: open BUY trade, set TP and SL.
7. Monitor open trade each candle.
8. Close on TP or SL.
9. Log every decision and result.

---

## 8. Suggested Code Structure

| Layer | Responsibility |
| --- | --- |
| Market data | Pull candles and volume from CoinEx (REST or websocket) |
| Indicators | Calculate EMA, RSI, MACD, Volume average |
| Strategy | Apply the 4 entry conditions, emit BUY or HOLD |
| Risk | Check capital percent, daily trade count, cooldown, size the position |
| Orders | Place, monitor, and close trades on CoinEx |
| Logging | Store every decision and trade for backtest review |

Keep each layer separate so it can be unit tested on its own.

---

## 9. Future Improvements

- Trailing stop loss to lock in profit.
- ATR based take profit and stop loss instead of fixed percent.
- Multi timeframe analysis (confirm 1h signal with 4h trend).
- AI prediction layer.
- News sentiment filter.

---

## 10. Notes

- Backtest on historical data before any live trade.
- Results change with market conditions.
- No strategy guarantees profit.
- Optimize parameters per coin, one at a time.
