Several trades can be open at once, and leverage is kept low enough that the stop loss is always hit before liquidation. One point to know first: the backtest never set a leverage number. It assumed every stop would work, and I worked out afterwards what leverage that required (section 3).

### 1. Entry conditions

**Indicators**, calculated on completed 4-hour candles:

- **EMA(200):** the average closing price of the last 200 candles, weighted towards recent ones.
- **20-candle high:** the highest high of the 20 candles before the current one, not counting the current candle.
- **ATR(14):** the average range of the last 14 candles, using Wilder's method. It measures volatility.

**When to buy.** Check at the close of each candle. Open a new long position if all of the following hold:

1. The candle closed above the previous 20-candle high.
2. The candle closed above the EMA(200).
3. At least 200 candles of history exist, so the EMA is fully formed.
4. The monthly loss cap has not been triggered. The cap blocks new trades once your balance is down 4% or more from where it stood at the start of the calendar month. That balance includes closed trades, fees and funding, but not open trades. The cap resets on the 1st of each month.
5. The position would be worth at least 5 USDT (Bybit's minimum order value).

**How the entry is filled:** a market buy at the next candle's open. The backtest added 0.05% slippage and charged the 0.055% taker fee.

**Several trades at once:** every candle that qualifies opens a new position, even if others are already open, and there is no limit on how many. In a strong trend, consecutive candles can each qualify, so positions build up. The most open at once in the backtest was seven.

### 2. Stop loss and take profit

**Calculation:** both use the entry fill price and the ATR of the candle that gave the signal.

- Stop loss = entry − 2 × ATR
- Take profit = entry + 4 × ATR

The possible gain is therefore twice the possible loss, before costs.

**Rules:**

- Both levels are set when the trade opens and never move. There is no trailing stop and no time exit, so a trade closes only at its stop or its target.
- **Stop:** a stop-market order, charged the taker fee (0.055%) plus 0.05% slippage. If a candle opens below the stop, it fills at that opening price.
- **Take profit:** a limit order, charged the maker fee (0.02%) and filled exactly at the target.
- **Unclear candles:** if one candle touches both levels, the trade counts as a loss.
- **Independence:** each position has its own stop and target and is managed on its own.
- **Funding:** while a position is open, it pays 0.01% of its value at 00:00, 08:00 and 16:00 UTC.

### 3. Position size and leverage

**Position size** comes from the risk rule, not from leverage:

> Quantity (BTC) = (1% × current balance) ÷ (entry − stop)

"Current balance" means the account balance after closed trades, fees and funding, not counting open trades. Each trade therefore loses about 1% of the account if it hits its stop. With several positions open, the total at risk adds up: seven open positions put about 7% at risk.

**Leverage in the backtest:** none was set. Scenario C did not model margin or liquidation, which is the same as assuming leverage low enough that liquidation always sits below the stop. All open positions together peaked at 3.2 times the account value.

**Highest leverage that keeps the stop working.** Bybit's isolated-margin liquidation price for a long is entry × (1 − 1/L) ÷ (1 − MMR), where L is the leverage and MMR is the maintenance margin rate (0.5% for BTCUSDT). Setting that equal to the stop gives the highest usable leverage for each trade:

> Maximum leverage = 1 ÷ [1 − (1 − s) × (1 − 0.005)]  
> where s = (entry − stop) ÷ entry

Across all 705 trades in scenario C, this maximum ranged from **9.5x** (the widest stop) to above 40x, with a median of **28x**. A fixed leverage of **9x or less** would therefore have kept every liquidation price below its stop over 2018–2026. Choose a level with some room below the calculated maximum, because funding taken from isolated margin and differences between Bybit's mark price and traded prices can move the liquidation price closer.

**Worked example** (10 000 USDT balance, entry at 60 000, ATR of 900):

|Item|Calculation|Result|
|---|---|---|
|Stop|60 000 − 2 × 900|58 200 (3.0% below entry)|
|Target|60 000 + 4 × 900|63 600|
|Quantity|100 ÷ 1 800|0.0556 BTC|
|Position value|0.0556 × 60 000|3 333 USDT|
|Highest usable leverage|1 ÷ [1 − 0.97 × 0.995]|28.7x|
|Margin at 9x|3 333 ÷ 9|370 USDT|
|Result at stop / at target|before fees and funding|about −100 / +200 USDT|

The leverage choice changes only the margin tied up (370 USDT at 9x) and how far away liquidation sits. It does not change the profit or loss at the stop or target.