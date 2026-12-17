# BTC Trend Breakout Bot – Technical Specification (Scenario C)

Dec 8, 2026 · @Jason Bouwer

## Document control

This specification defines version 1.0 of an automated bot that trades backtest scenario C on Bybit's BTCUSDT perpetual contract. It is a draft for the owner's personal account and is not approved for live trading.

|   |   |
|---|---|
|Item|Detail|
|Document|BTC Trend Breakout Bot – Technical Specification|
|Version|1.0 (draft)|
|Date|8 December 2026|
|Strategy reference|Backtest scenario C: 1% risk per lot, several lots open at once, no time exit, leverage kept below the liquidation threshold|
|Reference code|backtest_bybit_leverage.py (scenario C) and its trade log, bybit_backtest_trades.csv|
|Status|Draft – requires owner sign-off and Compliance confirmation before live use|

|   |   |   |   |
|---|---|---|---|
|Role|Name|Date|Signature|
|Owner||||
|Compliance (personal account trading)||||

**Important notice.** This document specifies a technical implementation for a personal trading account. It is not financial advice, an investment recommendation or a projection of returns. Backtest figures describe a historical simulation only and do not indicate future results. Leveraged derivatives can lose the margin committed within a short period. Capital Legacy's Compliance function must confirm that personal account trading requirements are met before the bot trades with real funds.

## 1. Purpose and scope

The bot trades one instrument, Bybit's BTCUSDT USDT-margined perpetual contract, buying only, on 4-hour candles, and must reproduce the scenario C rules exactly.

**In scope**

- Market data collection and validation
- Indicator calculation and signal generation
- Position sizing, leverage and margin management
- Order placement, stop-loss and take-profit management for each lot
- The monthly loss cap and other risk controls
- State persistence, logging, reconciliation and alerts

**Out of scope**

- Short positions, other symbols and other timeframes
- Parameter optimisation or discretionary trade selection
- Withdrawals or custody (the bot's API key has no withdrawal permission)
- Tax calculation (the bot exports records for a tax practitioner)

**Design principle.** Live behaviour must match the backtest. Any unavoidable difference is listed in section 18 and logged when it occurs.

## 2. Definitions and abbreviations

|                        |                                                                                                               |
| ---------------------- | ------------------------------------------------------------------------------------------------------------- |
| Term                   | Meaning                                                                                                       |
| Candle                 | A 4-hour price bar in UTC, starting at 00:00, 04:00, 08:00, 12:00, 16:00 or 20:00                             |
| Closed candle          | A candle whose 4-hour period has ended; the bot never acts on a candle still forming                          |
| EMA(200)               | Exponential moving average of the last 200 closing prices, weighted towards recent candles                    |
| ATR(14)                | Average true range over 14 candles using Wilder's smoothing; a measure of volatility in USDT                  |
| 20-candle high (HH20)  | The highest high of the 20 candles before the current candle, excluding the current candle                    |
| Lot                    | One entry created by one signal, with its own quantity, entry price, stop loss and take profit                |
| Position               | Bybit's single aggregate BTCUSDT long, into which all open lots are merged                                    |
| Wallet balance         | Account balance after closed trades, fees and funding, excluding unrealised profit or loss                    |
| Equity                 | Wallet balance plus unrealised profit or loss on open lots                                                    |
| Maker / taker          | A maker order rests on the order book before it fills; a taker order fills immediately against it             |
| Funding                | A payment between long and short holders every 8 hours that keeps the perpetual price close to the spot price |
| Isolated margin        | Margin assigned to one position only; a liquidation loses that margin and nothing else                        |
| MMR                    | Maintenance margin rate: the minimum margin, as a share of position value, needed to keep a position open     |
| Liquidation price (LP) | The mark price at which Bybit forcibly closes the position                                                    |
| R                      | The amount a lot risks at its stop: 1% of wallet balance at entry                                             |
| Monthly loss cap       | The rule that blocks new lots once the wallet is 4% below its value at the start of the calendar month        |

## 3. Trading venue and instrument

The bot trades Bybit's BTCUSDT USDT perpetual on VIP 0 terms: 0.02% maker and 0.055% taker fees, funding every 8 hours, and a 0.5% maintenance margin rate for positions up to 2,000,000 USDT.

|   |   |   |
|---|---|---|
|Parameter|Value used|Source|
|Exchange and account|Bybit Unified Trading Account, dedicated sub-account for the bot|–|
|Instrument|BTCUSDT linear perpetual (API category `linear`)|–|
|Position mode|One-way: one direction per contract at a time, so all lots merge into one long position|[Bybit position modes](https://www.bybit.com/en/help-center/article/Difference-Between-Position-Modes-One-Way-Mode-and-Hedge-Mode)|
|Margin mode|Isolated|[Bybit isolated margin](https://www.bybit.com/en/help-center/article/UTA-Trading-Rules-Liquidation-Process)|
|Fees (VIP 0, perpetual)|Maker 0.02%, taker 0.055% of order value|[Bybit fees](https://www.bybit.com/en-US/help-center/s/article/Bybit-s-Fees-That-You-Need-to-Know)|
|Funding|Settled at 00:00, 08:00 and 16:00 UTC on positions held at that moment; interest component 0.01% per interval; longs pay when the rate is positive|[Bybit funding rate](https://www.bybit.com/en/learn/bybit-guide/what-bybit-funding-rate-fee)|
|Leverage range|1x to 100x|[Bybit liquidation guide](https://www.bybit.com/en/wiki/article/crypto-liquidation-explained-complete-trading-guide/)|
|Maintenance margin rate|0.5% for position value up to 2,000,000 USDT|[Bybit maintenance margin](https://www.bybit.com/en/help-center/article/Maintenance-Margin-USDT-Contract)|
|Minimum order|0.001 BTC and 100 USDT notional (Bybit's published example)|[Bybit futures trading rules](https://www.bybit.com/en/help-center/article/Futures-Trading-Rules)|
|Tick size|0.1 USDT|[Bybit derivatives trading rules](https://www.bybit.com/en/help-center/article/Derivatives-Trading-Rules)|

Values stood as at 8 December 2026. The bot must read fee rates, tick size, quantity step, minimum order size and risk-limit tiers from the Bybit API at start-up, and use the live values rather than this table.

## 4. Configuration parameters

Strategy parameters are fixed at the scenario C values. Changing any of them creates a different strategy that must be backtested again. Operational parameters may be adjusted without re-testing the strategy.

|   |   |   |   |
|---|---|---|---|
|Parameter|Default|Type|Description|
|`symbol`|BTCUSDT|Strategy|Instrument traded|
|`interval`|240 minutes|Strategy|Candle length|
|`ema_length`|200|Strategy|EMA trend filter length|
|`breakout_lookback`|20|Strategy|Candles in the breakout high|
|`atr_length`|14|Strategy|ATR length (Wilder)|
|`stop_atr_multiple`|2.0|Strategy|Stop distance in ATRs|
|`target_atr_multiple`|4.0|Strategy|Target distance in ATRs|
|`risk_per_lot`|1.0% of wallet balance|Strategy|Loss per lot at its stop, before costs|
|`monthly_loss_cap`|4.0% of month-opening wallet|Strategy|Threshold that blocks new lots for the rest of the month|
|`max_open_lots`|Unlimited|Strategy|Scenario C sets no limit; the backtest reached 7|
|`leverage`|5x|Operational|Symbol leverage; sets margin posted only|
|`leverage_hard_cap`|9x|Operational|The bot refuses any setting above this|
|`liquidation_buffer`|1.0%|Operational|Liquidation price must sit at least this far below the lowest open stop|
|`margin_mode`|Isolated|Operational|Bybit margin mode|
|`position_mode`|One-way|Operational|Bybit position mode|
|`tpsl_mode`|Partial|Operational|One stop loss and one take profit per lot|
|`sl_trigger_by`|LastPrice|Operational|Stop trigger price type, matching the traded prices used in the backtest|
|`run_offset`|5 seconds|Operational|Delay after candle close before the cycle starts|
|`entry_deadline`|60 seconds|Operational|Unfilled entry quantity is cancelled after this time|
|`history_candles`|1,000|Operational|Closed candles loaded to calculate indicators|
|`drawdown_alert`|20% and 30% below peak equity|Operational|Alert levels only; no automatic halt|
|`environment`|Testnet|Operational|Testnet or live; live requires the go-live gate in section 16|

## 5. Market data and indicator calculations

The bot calculates every indicator from Bybit's own BTCUSDT perpetual 4-hour candles, using closed candles only.

**Data requirements**

1. Source: Bybit market kline data for category `linear`, symbol BTCUSDT, interval 240.
2. History: load at least 1,000 closed candles at start-up, then append each new closed candle.
3. Exclude the candle still forming. A candle is closed when its start time plus 4 hours is at or before the current UTC time.
4. Validate each update before use:
    1. Timestamps rise in exact 4-hour steps with no duplicates.
    2. High is at least the open and close; low is at most the open and close.
    3. Where two candles share a timestamp, keep the one whose open is nearest the previous close. The backtest data held two such corrupt rows.
    4. Reject a close more than 30% away from the median close of the previous 50 candles, and alert.
5. If a gap or failed check cannot be resolved by fetching the data again, skip signal evaluation for that cycle and alert. Exits are unaffected because they sit on the exchange.

**Formulas.** C, H and L are the close, high and low of candle t.

```latex
\mathrm{EMA}_t = \alpha C_t + (1-\alpha)\,\mathrm{EMA}_{t-1}, \qquad \alpha = \frac{2}{200+1}, \qquad \mathrm{EMA}_0 = C_0
```

```latex
\mathrm{TR}_t = \max\left(H_t - L_t,\; |H_t - C_{t-1}|,\; |L_t - C_{t-1}|\right)
```

```latex
\mathrm{ATR}_t = \mathrm{ATR}_{t-1} + \frac{\mathrm{TR}_t - \mathrm{ATR}_{t-1}}{14}, \qquad \mathrm{ATR}_0 = H_0 - L_0
```

```latex
\mathrm{HH20}_t = \max\left(H_{t-20}, \dots, H_{t-1}\right)
```

On identical input data, indicator values must match the reference script to within 0.01%.

## 6. Entry rules

The bot opens a new lot at the start of the next candle whenever a closed candle finishes above both its previous 20-candle high and its EMA(200), provided every risk check passes.

1. Evaluate once per closed candle, `run_offset` seconds after it closes. Start-up requires at least 200 closed candles.
2. Signal: the close of candle t is above HH20 for candle t, and above EMA(200) for candle t.
3. Open lots do not block a new entry. Each qualifying candle opens at most one lot, and the number of open lots is not limited.
4. Before ordering, every check below must pass:
    1. The monthly loss cap is not active for the month in which the entry would occur (section 11).
    2. The kill switch is off, and the latest data passed validation.
    3. The lot meets Bybit's minimum order quantity and notional value.
    4. Available balance covers the lot's margin at the set leverage plus the taker fee.
    5. The estimated liquidation price after the entry passes the check in section 8.
    6. Aggregate position value stays within the 2,000,000 USDT risk-limit tier.
5. If any check fails, place no order, record the reason, and alert when the failure concerns margin, liquidation or data.
6. If the checks pass, place a market buy for the lot quantity with its stop loss and take profit attached (section 10).
7. Cancel any quantity still unfilled after `entry_deadline`; the filled quantity becomes the lot.
8. A signal missed because the bot was offline at the candle close is logged and never entered late.

## 7. Position sizing

Each lot is sized so that a fill at its stop loses 1% of the wallet balance, before fees and slippage.

```latex
q = \frac{0.01 \times W}{E - S} = \frac{0.01 \times W}{2 \times \mathrm{ATR}_t}
```

q is the lot quantity in BTC, W is the wallet balance when the signal is evaluated, E is the expected entry price (the last traded price at submission) and S is the stop.

1. Round q down to Bybit's quantity step (0.001 BTC).
2. Lot value V = q × E. If V is below Bybit's minimum notional or q is below the minimum quantity, skip the entry.
3. The wallet balance excludes unrealised profit or loss. Entry fees and funding reduce it when charged.
4. Each lot risks about 1% independently. With several lots open, total risk is the sum: seven open lots put about 7% of the wallet at risk.
5. Because the stop distance is fixed at 2 × ATR, the risk per lot stays close to 1% even when the fill differs slightly from E.

## 8. Leverage and margin rules

Leverage is fixed for the symbol at 5x by default and never above 9x. It sets only the margin posted, because profit and loss come from the 1% sizing rule. The bot must keep the position's liquidation price below every open stop.

**Why 9x is the ceiling.** A lot's stop works only if its liquidation price sits below the stop. For one lot, the highest leverage that allows this is:

```latex
L_{\max} = \frac{1}{1 - (1 - s)(1 - \mathrm{MMR})}, \qquad s = \frac{E - S}{E}, \qquad \mathrm{MMR} = 0.005
```

Across the 705 backtest trades, the lowest value was 9.5x (the widest stop, 10.1% below entry) and the median was 28x. A hard cap of 9x therefore kept every historical stop valid. The 5x default leaves room for wider stops and for funding deductions.

**Rules**

1. Set isolated margin, one-way mode and the configured leverage at start-up, with the same leverage for buys and sells. Leverage applies to the whole BTCUSDT position, so every lot shares it.
2. Change leverage only when no lots are open. Refuse any value above `leverage_hard_cap`.
3. Before each entry, estimate the liquidation price of the combined position after the new lot. Eᵢ and qᵢ are the entry price and quantity of each lot including the new one, Q is their total quantity, and M is the isolated margin posted (current margin after funding deductions, plus V ÷ L for the new lot).

```latex
\mathrm{LP}_{\mathrm{est}} = \frac{\sum_i E_i q_i - M}{Q\,(1 - \mathrm{MMR})}
```

1. The entry proceeds only if the estimate is at least `liquidation_buffer` below the lowest stop among all lots, including the new one.

```latex
\mathrm{LP}_{\mathrm{est}} \le S_{\min} \times (1 - 0.01)
```

1. If the check fails, the bot may plan to add margin after the fill, provided available balance covers it. Otherwise it skips the entry and alerts.
2. After each fill, read the position's reported liquidation price from the API. If it breaches the buffer, add margin through Bybit's add-margin endpoint until it does not. If the balance is insufficient, stop opening new lots and alert.
3. Repeat this check every cycle and after each funding settlement, because funding taken from isolated margin moves the liquidation price up. Keep Bybit's automatic margin top-up switched off so that all margin changes are logged by the bot.
4. At 5x, total position value can reach about five times the wallet balance before margin runs out. The backtest peak was 3.2 times, so no historical entry would have been blocked.

## 9. Exit rules: stop loss and take profit

Each lot closes only at its own stop loss, 2 × ATR below entry, or its own take profit, 4 × ATR above entry. Both levels are fixed at entry, and there is no time exit.

```latex
S = E - 2 \times \mathrm{ATR}_t, \qquad T = E + 4 \times \mathrm{ATR}_t
```

ATRₜ is the ATR of the signal candle, and E is the entry price. Both levels are rounded to the 0.1 USDT tick size.

|   |   |   |   |   |
|---|---|---|---|---|
|Leg|Order type|Trigger|Quantity|Fee assumed|
|Stop loss|Conditional market sell, reduce-only|Last traded price falls to S|The lot's quantity|Taker, 0.055%|
|Take profit|Conditional limit sell at T, reduce-only|Last traded price rises to T|The lot's quantity|Maker, 0.02% (to be confirmed, section 18)|

**Rules**

1. The stop and target never move: no trailing, no move to break-even and no time exit.
2. When one leg fills, the other leg of the same lot is cancelled. The bot confirms the cancellation and removes any leftover order.
3. Each lot's exit orders are independent; exiting one lot never changes another lot's orders.
4. If price gaps through the stop, the market order fills at the next available price and the larger loss is accepted.
5. Funding never triggers an exit. Its effect on margin is handled in section 8.
6. The only discretionary exit is the kill switch's flatten command, which cancels all orders and closes the position at market (section 11).

## 10. Order execution and position management on Bybit

Bybit merges every lot into one BTCUSDT long in one-way mode, so the bot keeps its own record of lots. It gives each lot a separately sized stop loss and take profit through Bybit's partial-position TP/SL mode. [Bybit's Set Trading Stop documentation](https://bybit-exchange.github.io/docs/v5/position/trading-stop) states that this mode allows several TP/SL orders on one position, with the take-profit and stop-loss sizes of each pair equal.

1. **Start-up configuration.** Set one-way position mode, isolated margin, leverage, partial TP/SL mode, and automatic margin top-up off. Read instrument limits (tick size, quantity step, minimum order, risk tiers) and the account's fee rates.
2. **Entry order.** Submit a market buy through [Bybit's create-order endpoint](https://bybit-exchange.github.io/docs/v5/order/create-order) with these settings:
    1. A unique `orderLinkId` derived from the signal candle (for example `C-20261208T0800`), so that a retried request can never open a second lot.
    2. `takeProfit` = T and `stopLoss` = S, calculated from the expected entry price.
    3. `tpslMode` = Partial, `tpOrderType` = Limit with `tpLimitPrice` = T, `slOrderType` = Market, and both trigger types set to LastPrice.
3. **Fill confirmation.** Read the fill from the execution records: average price, quantity and fee. Record the lot.
4. **Protection check.** Confirm that exactly one stop loss and one take profit exist for the lot's quantity. If either is missing, place it through the Set Trading Stop endpoint. If the lot is still unprotected after 30 seconds, close it at market and alert. An unprotected lot is never allowed to remain open.
5. **Margin check.** Run the liquidation-price check in section 8, using [Bybit's add-margin endpoint](https://bybit-exchange.github.io/docs/v5/position/manual-add-margin) if margin must be added.
6. **Exit handling.** Listen to Bybit's private order and execution streams, with REST polling as a fallback. When a leg fills, match it to its lot, cancel the other leg, and record the exit price, fees and profit or loss.
7. **Reconciliation.** Every cycle, check three things:
    
    1. The total quantity of open lots equals the exchange position size.
    2. Every lot has exactly one stop loss and one take profit.
    3. No reduce-only order exists without a matching lot.
    
      
    Any mismatch stops new entries and raises an alert for manual review.
8. **Retries.** Retry transient API errors with exponential back-off. Never retry errors caused by size or margin. Stay within Bybit's rate limits.

## 11. Risk controls

The bot enforces scenario C's two strategy limits, 1% risk per lot and the 4% monthly loss cap, together with operational safeguards that keep every lot protected and every liquidation price below its stop.

|   |   |   |
|---|---|---|
|Control|Rule|Action when triggered|
|Risk per lot|1% of wallet balance at the stop, before costs|Size every lot by the section 7 formula|
|Monthly loss cap|Wallet balance at or below 96% of its value at 00:00 UTC on the 1st of the month|No new lots until the next month starts; open lots keep their orders|
|Leverage hard cap|Never above 9x|Refuse the setting and alert|
|Liquidation buffer|Liquidation price at least 1% below the lowest open stop|Add margin, or stop new entries and alert|
|Lot protection|Every lot has one stop loss and one take profit|Close any lot left unprotected for 30 seconds|
|Data validation|Candles pass every section 5 check|Skip entries for that cycle and alert|
|Reconciliation|Bot records match the exchange|Stop new entries and alert|
|Kill switch|A manual flag|Stop new entries; the flatten option cancels all orders and closes the position at market|
|Drawdown alerts|Equity 20% and 30% below its peak|Alert only; the backtest's largest fall was 28.7%|
|Liquidation or auto-deleveraging event|Any such event reported by Bybit|Stop all entries and alert for manual review|

The monthly cap counts closed trades, fees and funding as they are charged. It blocks entries only; it does not close open lots. In the backtest the worst month still reached −8.8%, because open lots continued to lose after the cap took effect.

## 12. Processing cycle

Every 4-hour cycle records exits and confirms that margin is safe before it evaluates a new entry. A lot is opened only when the records reconcile, the data is valid, the signal fires and every risk check passes.

[embed: node/8bf1a8ae-1242]

Stop losses and take profits sit on the exchange, so open lots stay protected between cycles and while the bot is offline.

## 13. State management, logging and reconciliation

The bot stores every lot, order and monthly balance in a persistent database. After a restart it rebuilds its state from that record and from the exchange before it trades again.

**Records kept**

|   |   |
|---|---|
|Record|Fields|
|Lots|Lot ID, signal candle time, `orderLinkId`, entry order ID, quantity, entry price, stop, target, stop order ID, take-profit order ID, status, exit time, exit price, exit reason, fees, funding share, profit or loss|
|Cycles|Candle time, indicator values (close, HH20, EMA, ATR), signal yes or no, checks passed or failed, action taken|
|Monthly state|Month, opening wallet balance, cap triggered (yes or no) and when|
|Margin events|Time, liquidation price before and after, margin added, reason|
|Alerts|Time, severity, message, acknowledged by and when|

**Rules**

1. Record each order intent, including its `orderLinkId`, before the request is sent, and update the record when Bybit responds.
2. On restart, load the database and then read the exchange position, open orders and executions since the last checkpoint. Reconcile them (section 10) before evaluating any signal.
3. Bybit charges funding on the combined position. For reporting, the bot splits each funding charge across open lots in proportion to quantity.
4. Write structured logs with UTC timestamps. Keep trade and funding records for tax purposes, for the period a registered tax practitioner confirms.
5. Store API credentials encrypted, outside the code base. Never write them to logs.
6. Send a daily report at 00:05 UTC showing equity, open lots, month-to-date result, cap status and the distance from liquidation price to the lowest stop.

## 14. Error handling and failure modes

When anything fails, the bot's default is to stop opening new lots and leave existing exits in place on the exchange, where they protect open lots even if the bot is offline.

|   |   |   |
|---|---|---|
|Failure|How it is detected|Required response|
|Exchange API unavailable or timing out|Request errors or no response|Retry with back-off for up to 3 minutes; skip the entry if `entry_deadline` passes; alert|
|Missing, duplicate or corrupt candles|Section 5 checks|Fetch again; if unresolved, skip signal evaluation and alert|
|Entry order rejected|Bybit error code|Record the reason; do not retry size or margin errors; alert|
|Entry partly filled|Filled quantity below the order quantity|Treat the filled quantity as the lot; resize its stop and target; cancel the rest|
|Stop or target not placed|Protection check|Retry 3 times within 30 seconds; then close the lot at market and alert|
|Leftover exit order after a lot closes|Reconciliation|Cancel it|
|Position size differs from the lot records|Reconciliation|Stop new entries; alert for manual review|
|Liquidation price too close to a stop|Margin check|Add margin; if the balance is insufficient, stop new entries and alert|
|Bot crash or restart|Process monitor or heartbeat|Restart, rebuild state (section 13), reconcile, then resume|
|Clock drift|Comparison with server time each cycle|Resynchronise the system clock; skip the cycle if drift exceeds 1 second|
|Exchange maintenance|Bybit status or error codes|Pause; reconcile after it resumes; do not enter signals missed during the outage|
|Liquidation or auto-deleveraging|Position status or account events|Stop all entries; alert; manual review before restart|

## 15. Backtest reference results

From 3 February 2018 to 15 June 2026, scenario C grew 10,000 USDT to 34,903 USDT (+249.0%, or 16.1% a year), with a largest fall from a high point of 28.7%. These are historical simulation results, not a forecast.

|   |   |   |
|---|---|---|
|Measure|Scenario C (this bot)|Original rules, for comparison|
|End value from 10,000 USDT|34,903 USDT|16,754 USDT|
|Total return|+249.0%|+67.5%|
|Return per year|+16.1%|+6.4%|
|Largest fall from a high point|−28.7%|−11.6%|
|Trades|705|327|
|Winning trades|42.6%|44.3%|
|Profitable months (of 101)|40|45|
|Worst month|−8.8%|−4.2%|
|Longest run of losing months|6|5|
|Most lots open at once|7|1|
|Peak total position value|3.2 × equity|1.0 × equity|
|Holding time|Median 40 hours; longest 784 hours|Average 56 hours; longest 120 hours|
|Fees paid|6,150 USDT|1,646 USDT|
|Funding paid|4,800 USDT|1,019 USDT|

[embed: node/f30a5f06-367b]

Scenario C swung further than the original rules in both directions. It lost money in three of the nine calendar periods; the original rules lost money in four.

**Basis and limitations**

- Prices were Binance spot BTC/USDT 4-hour candles, standing in for Bybit's mark and traded prices. Two corrupt rows dated 6 July 2018 were removed.
- Bybit's December 2026 fees and margin rules were applied to the whole period.
- Funding was a constant 0.01% every 8 hours. At 0.02% the total return falls to +188% (13.5% a year), and at 0.03% to +142% (11.1% a year).
- Liquidation was not modelled, which assumes the section 8 leverage rules always hold.
- Take-profit exits were charged the maker fee. Market fills carried 0.05% slippage.
- Bitcoin itself rose 673% over the same period, with a largest fall of 77%.
- Past results do not indicate future results.

## 16. Testing and deployment plan

The bot moves to live trading only after it passes five test stages in order and the go-live gate is signed off.

1. **Unit tests.** Indicators, sizing, stop and target levels, the liquidation estimate and the monthly cap must match the reference script on identical inputs, to within 0.01%.
2. **Historical replay.** Run the decision engine over the 2018–2026 candles against a simulated exchange. It must produce the same 705 scenario C lots as bybit_backtest_trades.csv: same entry candles, levels and exit reasons.
3. **Bybit testnet, at least four weeks.** Confirm the following:
    1. Partial-position stop losses and take profits behave as specified.
    2. When one leg of a lot fills, the other is cancelled.
    3. The reported liquidation price matches the section 8 estimate.
    4. The add-margin step, reconciliation, restart recovery and kill switch all work.
4. **Failure drills.** Stop the process mid-entry, block API access, and manually cancel one exit order. Confirm that each case is detected and handled as section 14 requires.
5. **Limited live trading, at least two months.** Use the smallest practical capital. Compare actual fills, fees, funding and slippage with the backtest assumptions, and record every difference.
6. **Go-live gate.** All of the following are required:
    1. Owner sign-off.
    2. Written Compliance confirmation on personal account trading.
    3. Every section 18 item closed.
    4. Stage 5 differences reviewed and accepted.

## 17. Regulatory, compliance and security requirements

The bot may trade live only after Compliance confirms that personal account trading requirements are met, the owner has checked Bybit's South African authorisation, and the security controls below are in place.

**Regulatory**

- **FAIS.** Crypto assets were declared financial products under the FAIS Act by General Notice 1350 of 19 October 2022, and crypto trading platforms must be licensed ([DLA Piper summary](https://www.dlapiper.com/insights/publications/2026/01/fsca-update-on-licensing-and-supervision-of-crypto-asset-service-providers)).
- **Bybit in South Africa.** Bybit operates through Bybit Fintech FZE, which acts as juristic representative of Altify SA Capital (Pty) Ltd, an authorised financial services provider, FSP No. 52727 ([Bybit, April 2026](https://www.bybit.com/en/press/post/bybit-pay-expands-to-south-africa-with-moneybadger-enabling-nationwide-crypto-qr-payments-blt3755590f8f1f8fd2)). The FSCA cautioned the public against dealing with Bybit in February 2022 ([Decrypt](https://decrypt.co/91861/south-african-regulator-fsca-cautions-consumers-against-ftx-bybit)). The owner must confirm on the FSCA register that this authorisation covers leveraged derivatives for retail clients.
- **Tax.** SARS applies the normal income tax rules to gains and losses on crypto assets ([SARS](https://www.sars.gov.za/businesses-and-employers/crypto-assets-tax/)). Regular short-term trading of this kind is likely to be treated as revenue. A registered tax practitioner must confirm the treatment and the records required.
- **Exchange control.** The owner must confirm how funding an offshore exchange account is treated under exchange control rules.

**Capital Legacy requirements**

- Obtain written Compliance confirmation that personal account trading requirements are met, and make any disclosures they require.
- Run the bot only on personal equipment and accounts, never on Capital Legacy systems, networks or devices.
- Use no confidential or non-public information in operating the bot.

**Security**

- Use a dedicated Bybit sub-account that holds only the bot's capital.
- Give the API key trading permission only. Disable withdrawals and restrict access to the bot server's IP address.
- Enable two-factor authentication on the Bybit account. Store credentials encrypted and rotate them at least every 90 days.
- Keep personal information to the minimum needed. Logs must never contain credentials.

## 18. Assumptions and open items

Thirteen items must be closed before the go-live gate. Five known differences between the live bot and the backtest are accepted and must be logged when they occur.

**Open items**

- Confirm the account's actual fee rates, which can vary by region.
- On testnet, confirm that a market order accepts a partial-mode stop loss and limit take profit at creation, and that the two legs cancel each other.
- Confirm whether a partial-mode limit take profit is charged the maker or the taker fee.
- Confirm the minimum order quantity, minimum notional value and quantity step from the instrument data.
- Confirm that the reported liquidation price for an isolated one-way position stays correct after several additions and funding deductions.
- Rerun the backtest on Bybit's own BTCUSDT perpetual candles, in place of Binance spot data.
- Rerun the backtest using Bybit's historical funding rates, in place of a constant 0.01%.
- Owner decision: whether to limit the number of open lots (scenario C sets none; the backtest reached 7).
- Owner decision: whether to halt automatically at a set fall from peak equity (scenario C has no halt).
- Written Compliance confirmation on personal account trading.
- Check of Bybit's South African authorisation on the FSCA register.
- Confirmation of the exchange control treatment of funding the Bybit account.
- Tax treatment and record-keeping confirmed with a registered tax practitioner.

**Accepted differences from the backtest**

|   |   |   |
|---|---|---|
|Area|Backtest|Live bot|
|Stop and target base|Actual fill price|Expected entry price, so both legs are attached at order creation|
|Price data|Binance spot candles|Bybit perpetual candles and mark price|
|Funding|Constant 0.01% every 8 hours|Actual rates charged|
|Take-profit fee|Maker, 0.02%|As charged; possibly taker|
|Minimum order value|5 USDT|Bybit's live minimum (published example 100 USDT)|

## Appendix A: Worked example

On a 10,000 USDT wallet, a signal with entry at 60,000 USDT and ATR of 900 produces a 0.055 BTC lot that risks 99 USDT. At 5x its liquidation price sits 19.6% below entry.

**Lot 1**

|   |   |   |
|---|---|---|
|Item|Calculation|Result|
|Stop loss|60,000 − 2 × 900|58,200 USDT (3.0% below entry)|
|Take profit|60,000 + 4 × 900|63,600 USDT|
|Quantity|100 ÷ 1,800 = 0.0556, rounded down|0.055 BTC|
|Lot value|0.055 × 60,000|3,300 USDT|
|Risk at stop|0.055 × 1,800|99.00 USDT|
|Margin at 5x|3,300 ÷ 5|660 USDT|
|Liquidation price|(3,300 − 660) ÷ (0.055 × 0.995)|48,241 USDT|
|Buffer check|48,241 ≤ 58,200 × 0.99 = 57,618|Pass|
|Highest usable leverage for this lot|1 ÷ (1 − 0.97 × 0.995)|28.7x|
|Entry fee (taker)|3,300 × 0.055%|1.82 USDT|
|Net result at stop|−99.00 − 1.82 − 1.76 (exit fee)|−102.58 USDT, before slippage|
|Net result at target|+198.00 − 1.82 − 0.70 (exit fee)|+195.49 USDT|
|Funding per 8-hour settlement|3,300 × 0.01%|0.33 USDT|

**Lot 2, added while lot 1 is open.** A second signal has entry at 62,000 and ATR of 950. Its stop is 60,100, its quantity 0.052 BTC, its value 3,224 USDT and its margin 644.80 USDT. The combined position is 0.107 BTC at an average entry of 60,972. Its estimated liquidation price is (6,524 − 1,304.80) ÷ (0.107 × 0.995) = 49,023. The lowest stop is still lot 1's 58,200, so the check against 57,618 passes and the entry proceeds.

## Appendix B: Formula summary

Every calculation the bot performs is listed below, in the order the bot uses them. W is the wallet balance, E the entry price, S the stop, T the target, L the leverage and MMR = 0.005.

Entry signal for closed candle t:

```latex
C_t > \mathrm{HH20}_t \quad \text{and} \quad C_t > \mathrm{EMA}_t
```

Stop, target and quantity:

```latex
S = E - 2\,\mathrm{ATR}_t, \qquad T = E + 4\,\mathrm{ATR}_t, \qquad q = \left\lfloor \frac{0.01\,W}{E - S} \right\rfloor_{0.001}
```

Margin per lot:

```latex
M_{\mathrm{lot}} = \frac{q\,E}{L}
```

Highest leverage that keeps one lot's liquidation price below its stop:

```latex
L_{\max} = \frac{1}{1 - \left(1 - \frac{E - S}{E}\right)(1 - \mathrm{MMR})}
```

Estimated liquidation price of the combined position, and the check it must pass:

```latex
\mathrm{LP}_{\mathrm{est}} = \frac{\sum_i E_i q_i - M}{Q\,(1 - \mathrm{MMR})} \le S_{\min}\,(1 - 0.01)
```

Monthly loss cap, which blocks new lots while true:

```latex
W_{\mathrm{now}} \le 0.96 \times W_{\mathrm{month\ start}}
```

Funding charged at each settlement, where P is the mark price:

```latex
F = Q \times P \times \text{funding rate}
```

## Sources

- [Bybit's fees that you need to know](https://www.bybit.com/en-US/help-center/s/article/Bybit-s-Fees-That-You-Need-to-Know)
- [Bybit funding rate guide](https://www.bybit.com/en/learn/bybit-guide/what-bybit-funding-rate-fee)
- [Bybit maintenance margin (USDT contracts)](https://www.bybit.com/en/help-center/article/Maintenance-Margin-USDT-Contract)
- [Bybit liquidation process and isolated-margin liquidation price](https://www.bybit.com/en/help-center/article/UTA-Trading-Rules-Liquidation-Process)
- [Bybit crypto liquidation guide (leverage range)](https://www.bybit.com/en/wiki/article/crypto-liquidation-explained-complete-trading-guide/)
- [Bybit futures trading rules (minimum order)](https://www.bybit.com/en/help-center/article/Futures-Trading-Rules)
- [Bybit derivatives trading rules (tick size)](https://www.bybit.com/en/help-center/article/Derivatives-Trading-Rules)
- [Bybit position modes](https://www.bybit.com/en/help-center/article/Difference-Between-Position-Modes-One-Way-Mode-and-Hedge-Mode)
- [Bybit API: Set Trading Stop](https://bybit-exchange.github.io/docs/v5/position/trading-stop)
- [Bybit API: Create Order](https://bybit-exchange.github.io/docs/v5/order/create-order)
- [Bybit API: Add or Reduce Margin](https://bybit-exchange.github.io/docs/v5/position/manual-add-margin)
- [Bybit API: Instruments Info](https://bybit-exchange.github.io/docs/v5/market/instrument)
- [Bybit Pay expands to South Africa (juristic representative arrangement)](https://www.bybit.com/en/press/post/bybit-pay-expands-to-south-africa-with-moneybadger-enabling-nationwide-crypto-qr-payments-blt3755590f8f1f8fd2)
- [Decrypt: FSCA cautions consumers against FTX and Bybit](https://decrypt.co/91861/south-african-regulator-fsca-cautions-consumers-against-ftx-bybit)
- [DLA Piper: FSCA update on licensing of crypto asset service providers](https://www.dlapiper.com/insights/publications/2026/01/fsca-update-on-licensing-and-supervision-of-crypto-asset-service-providers)
- [SARS: Crypto assets and tax](https://www.sars.gov.za/businesses-and-employers/crypto-assets-tax/)
- Backtest files: backtest_bybit_leverage.py, bybit_backtest_trades.csv, bybit_backtest_monthly_returns.csv