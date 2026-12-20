## 0. Data Requirements

### Raw Data

Below are all **raw input values** required to run every formula and check across all three sections (including the Altman Z-Score). Derived figures like returns, ratios, margins, EBITDA, FCF, Net Debt, Working Capital, $\Delta\text{NWC}$, and betas are omitted from the fetch list because they are calculated directly from these raw inputs.

  

### Data Scope & Period Key

- **Latest:** Most recent reported quarter/annual balance sheet or live market quote.
    
- **5–10 yr annual:** Consecutive annual filings (pull 1 extra prior year whenever an average or YoY change is needed—e.g., 6 years of Revenue to get 5 YoY growth rates).
    
- **Same currency:** Pull all prices, financials, bond yields, and tax rates in the same currency.
    

#### 1. Market & Price Data

|**Data Value**|**History / Frequency**|**Used For**|
|---|---|---|
|**Stock closing price (adjusted for splits & dividends)**|24–36 months monthly (or 104–156 weeks weekly) + latest spot price|Industry Independence, Industry Alpha, Portfolio Diversification, Candidate Correlation, DCF Margin of Safety|
|**Industry / sector ETF or index price**|Matching 24–36 months monthly (or 104–156 weeks weekly)|Industry Independence ($1 - R^2$), Industry Alpha, sector beta ($\beta_{\text{ind}}$)|
|**Broad market index price**|2–5 years monthly|Regression beta vs. overall market (if computing $\beta_{\text{ind}}$ manually)|
|**Current market capitalization**|Latest|Altman Z-Score ($X_4$); peer-level market cap feeds $E$ in Industry WACC|
|**Portfolio holdings' closing prices (adjusted)**|Matching monthly (or daily/weekly) series for each holding|Weighted Pairwise Correlation, Diversification Ratio, Candidate Correlation|
|**Portfolio holding weights ($w_i$)**|Latest (or position market values)|Weighted Pairwise Correlation, Diversification Ratio, Portfolio return series|

#### 2. Macro & Jurisdictional Inputs

|**Data Value**|**History / Frequency**|**Used For**|
|---|---|---|
|**10-year government bond yield ($R_f$)**|Latest (in the stock's cash-flow currency)|Industry $K_e$, Industry $K_d$, WACC benchmark spread, terminal growth cap ($g_\infty \le R_f$)|
|**Equity Risk Premium (ERP)**|Current market assumption|Industry Cost of Equity ($K_e$)|
|**Statutory corporate tax rate ($T$)**|Current (company's primary jurisdiction)|ROIC, $\beta_{\text{ind}}$ re-levering, $K_d$, FCFF _(can cross-check with effective tax rate below)_|
|**Local inflation rate**|Latest / expected annual|Converting nominal projections into real growth; bounding $g_\infty$|

#### 3. Company Income Statement

|**Data Value**|**History / Frequency**|**Used For**|
|---|---|---|
|**Total Revenue (Sales)**|5–10 yr annual _(+ 12–20 quarters if running quarterly independence)_|YoY Growth, FCF Margin, Operating Margin, Growth Volatility, Revenue Sensitivity, DOL, Asset Turnover, Altman Z ($X_5$)|
|**Operating Income (EBIT)**|5–10 yr annual|ROIC, Economic Spread, ICR, Operating Margin, Margin Volatility, Earnings Sensitivity, DOL, Rate-Shock ICR, Altman Z ($X_3$)|
|**Interest Expense**|5–10 yr annual (keep gross vs. net consistent)|ICR, FCFF, effective borrowing rate fallback|
|**Pre-Tax Income (EBT) & Income Tax Expense**|3–5 yr annual|Effective tax rate cross-check ($T = \text{Tax Expense} \div \text{EBT}$)|
|**Net Income**|5–10 yr annual|Cash Conversion ratios, ROA, ROE, Retention Ratio ($b$), Net Margin, projected book Assets|
|**Diluted shares outstanding**|Latest|DCF Intrinsic Value per share|

#### 4. Company Balance Sheet & Debt Footnotes

|**Data Value**|**History / Frequency**|**Used For**|
|---|---|---|
|**Cash & cash equivalents**|5–10 yr annual + latest|ROIC, Net Debt, $\Delta\text{Cash}$, $\Delta\text{NWC}$ exclusion, Maturity ratios, DCF EV-to-Equity bridge|
|**Short-term investments (marketable securities)**|Latest _(0 if none)_|Cash/TL ratio; excluding cash-like assets from $\Delta\text{NWC}$|
|**Current Assets**|5–10 yr annual + latest|CA/TL ratio, Working Capital (Altman Z $X_1$), $\Delta\text{NWC}$|
|**Current Liabilities**|5–10 yr annual + latest|Working Capital (Altman Z $X_1$), $\Delta\text{NWC}$|
|**Total Assets**|5–10 yr annual + latest|ROA, IGR, Asset Turnover, Debt/Assets, Asset Haircut Buffer, Altman Z ($X_1, X_2, X_3, X_5$)|
|**Goodwill** _(and optionally other intangibles)_|Latest|Tangible Debt/Assets check ($\text{Total Assets} - \text{Goodwill}$)|
|**Short-term debt / current portion of long-term debt** _(incl. current leases if reported)_|5–10 yr annual + latest|Total Debt, 1-Year Maturity Check, excluding debt from $\Delta\text{NWC}$|
|**Long-term debt** _(incl. long-term leases if reported)_|5–10 yr annual + latest|Total Debt, Net Debt, Debt/Assets, Debt/EBITDA, EV-to-Equity bridge, 5-year debt roll-forward|
|**Debt maturity schedule (principal due in Year 1 & Year 2)**|Latest annual report footnote|24-Month Maturity Wall check _(Year 2 principal does not appear on the main balance sheet)_|
|**Total Liabilities**|Latest|CA/TL, Cash/TL, Altman Z ($X_4$)|
|**Total Shareholders' Equity**|3–5 yr annual + latest|ROIC, ROE (and Sustainable Growth Rate)|
|**Retained Earnings**|Latest|Altman Z ($X_2$)|
|**Minority Interest (Non-Controlling Interest)**|Latest _(0 if none)_|DCF EV-to-Equity bridge|
|**Weighted-average interest rate on existing debt ($r_{\text{current}}$)**|Latest debt footnote _(or derive via $\text{Interest Expense} \div \text{Average Total Debt}$)_|Rate-Shock ICR stress test|

#### 5. Company Cash Flow Statement

|**Data Value**|**History / Frequency**|**Used For**|
|---|---|---|
|**Operating Cash Flow (OCF)**|5–10 yr annual|FCF, FCFF, Cash ICR, Self-Funding Ratio, Operating Cash Conversion|
|**Capital Expenditures (CapEx)**|5–10 yr annual|FCF, FCFF, Self-Funding Ratio, Reinvestment Rate|
|**Depreciation & Amortization (D&A)**|3–5 yr annual + latest|EBITDA ($\text{EBIT} + \text{D\&A}$), Reinvestment Rate ($\text{CapEx} - \text{D\&A}$)|
|**Cash Interest Paid**|Latest _(+ 3–5 yr if trending; often in supplemental disclosures)_|Cash ICR|
|**Dividends Paid (cash)**|5–10 yr annual|Self-Funding Ratio, Retention Ratio ($b$), Organic Cash Ratio, Assets projection|
|**Share-Based Compensation (SBC)**|3–5 yr annual|SBC-Adjusted Cash Conversion|
|**Net Debt Issued / (Repaid)**|3–5 yr annual|Organic Cash Ratio|
|**Gross Shares Issued (proceeds) & Share Buybacks (cash)**|3–5 yr annual|Organic Cash Ratio _(pulling both separately prevents double-counting buybacks when computing $\Delta\text{Cash} - \text{Net Debt Issued} - \text{Shares Issued} + \text{Buybacks} + \text{Dividends}$)_|

_(Note: $\Delta\text{Cash}$ comes directly from consecutive Balance Sheet Cash figures—or pull the Cash Flow Statement's **Net Change in Cash** line item directly, excluding FX translation if you want pure operating/investing/financing flow.)_

  

#### 6. Peer Group & Industry Data (5–10 Direct Competitors)

| **Data Value**                                 | **History / Frequency**                                               | **Used For**                                                                                                                                                                               |
| ---------------------------------------------- | --------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Peer ticker list (5–10 competitors)**        | Static cohort                                                         | Defining the peer benchmark set                                                                                                                                                            |
| **Peer closing prices (monthly)**              | 2–5 years monthly                                                     | Peer betas (for $\beta_{\text{ind}}$)                                                                                                                                                      |
| **Peer market capitalization ($E_j$)**         | Latest                                                                | Industry $E / (D+E)$ weight and $D/E_{\text{ind}}$                                                                                                                                         |
| **Peer total debt ($D_j$)**                    | Latest (short + long + leases)                                        | Industry $D / (D+E)$ weight, $D/E_{\text{ind}}$, Peer Debt/EBITDA                                                                                                                          |
| **Peer total revenue**                         | 5–10 yr annual _(+ 12–20 quarters if running quarterly independence)_ | Peer Median YoY Growth, Relative Growth Gap, Growth Gap vs. Market, and aggregate **Industry Revenue** for sensitivity slopes _(unless using a published industry revenue series instead)_ |
| **Peer Operating Income (EBIT)**               | 3–5 yr annual                                                         | Peer Median Operating Margin (Margin Spread)                                                                                                                                               |
| **Peer Interest Expense & Average Total Debt** | Latest + prior year                                                   | Peer Median effective borrowing rate & credit spread ($\text{CS}_{\text{ind}}$)                                                                                                            |
| **Peer OCF & CapEx**                           | 3–5 yr annual + latest                                                | Peer Median FCF Margin                                                                                                                                                                     |
| **Peer D&A**                                   | Latest                                                                | Peer Median Debt/EBITDA (Relative Leverage)                                                                                                                                                |
| **Peer statutory tax rates ($T_j$)**           | Current                                                               | Unlevering and re-levering peer betas _(only if peers span multiple countries)_                                                                                                            |

_Shortcut:_ If you pull published industry **unlevered beta ($\beta_u$)**, **average $D/E$**, and **credit spread ($\text{CS}_{\text{ind}}$)** from a public dataset (e.g., NYU Stern / Damodaran tables), you can skip peer monthly prices, peer interest expense, and peer tax rates.

#### 7. User-Defined Model Assumptions (Not Fetched)

- **Projection horizon** (default: **5 years**)
    
- **Debt paydown allocation ($p$)** — percentage of annual FCF applied to reducing debt (0%–100%; test `p = 0%` for the no-paydown stress case)
    
- **Base projected revenue/FCF growth rate ($g$)** — used for Year 1–5 DCF & projections
    
- **Perpetual terminal growth rate ($g_\infty$)** — set at or below $R_f$ / nominal GDP
    
- **Target company growth rate** — optional override of peer median revenue growth in the IGR Gap check
    
- **Stress-test shocks** — Interest rate jump (default: **+2.0 pp**) and Operating margin drop (default: **−2.0 pp**)

### Derived values

#### Sign & Period Conventions

- **Positive magnitudes:** Enter **CapEx**, **Dividends Paid**, **Share Buybacks**, and **Cash Interest Paid** as positive numbers in the formulas below (many APIs return them as negative outflows—take absolute values first).
    
- **Sample statistics:** Use $n - 1$ sample formulas (`STDEV.S`, `VAR.S`, `COVARIANCE.S`) across historical periods.
    
- **Negative denominators:** For YoY percentage changes (`%Δ`), skip or flag periods where the prior-year base is zero or negative so turnarounds do not invert growth signs or regression slopes.
    
- **Subscripts:** $t$ = current period, $t-1$ = prior period, $j$ = individual peer, $\text{ind}$ = industry/peer group, $p$ = portfolio.
    

#### 1. Market Returns, Volatility & Betas

|**Derived Value**|**Formula**|**Notes / Spreadsheet Equivalent**|
|---|---|---|
|**Periodic Return ($r_t$)**|$\frac{P_t - P_{t-1}}{P_{t-1}}$|Use split- and dividend-adjusted prices|
|**Average Periodic Return ($\bar{r}$)**|$\frac{1}{n}\sum_{t=1}^{n} r_t$|`AVERAGE(r)`|
|**Return Standard Deviation ($\sigma_i$)**|$\sqrt{\frac{1}{n-1}\sum_{t=1}^{n}(r_{i,t} - \bar{r}_i)^2}$|`STDEV.S(r_i)`|
|**Normalized Portfolio Weight ($w_i$)**|$\frac{\text{Position Value}_i}{\sum_{k=1}^{N} \text{Position Value}_k}$|Ensures $\sum w_i = 1$|
|**Portfolio Return Series ($r_{p,t}$)**|$\sum_{i=1}^{N} w_i r_{i,t}$|Run for each period $t$|
|**Portfolio Volatility ($\sigma_p$)**|$\text{STDEV.S}(r_{p,1..n})$|Std dev of the series above|
|**Pairwise Correlation ($r_{ij}$)**|$\frac{\sum (r_{i,t} - \bar{r}_i)(r_{j,t} - \bar{r}_j)}{\sqrt{\sum (r_{i,t} - \bar{r}_i)^2 \sum (r_{j,t} - \bar{r}_j)^2}}$|`CORREL(r_i, r_j)`|
|**Weighted Avg Pairwise Correlation ($\bar{r}_w$)**|$\frac{\sum_{i < j} w_i w_j r_{ij}}{\sum_{i < j} w_i w_j}$|Upper triangle avoids double-counting; identical result to summing $i \neq j$|
|**Diversification Ratio (DR)**|$\frac{\sum_{i=1}^{N} w_i \sigma_i}{\sigma_p}$|Uses matching return frequency for $\sigma_i$ and $\sigma_p$|
|**Candidate Correlation**|$\text{CORREL}(r_{\text{candidate}},\, r_p)$|Evaluated before adding a position|
|**Coefficient of Determination ($R^2$)**|$\left[\text{CORREL}(r_{\text{stock}},\, r_{\text{ind}})\right]^2$|`RSQ(r_stock, r_ind)`; independence score $= 1 - R^2$|
|**Levered Beta ($\beta_{\text{vs-mkt}}$ or $\beta_{\text{vs-sector}}$)**|$\frac{\text{COVARIANCE.S}(r_y,\, r_x)}{\text{VAR.S}(r_x)}$|`SLOPE(r_y, r_x)` where $r_x$ is broad market (for CAPM) or sector index (for Alpha)|
|**Peer Unlevered Beta ($\beta_{u,j}$)**|$\frac{\beta_{j,\text{vs-mkt}}}{1 + (1 - T_j)\left(D_j / E_j\right)}$|Hamada equation; use each peer's tax rate, total debt, and market cap|
|**Industry Unlevered Beta ($\beta_u$)**|$\frac{1}{m}\sum_{j=1}^{m} \beta_{u,j}$|Or `MEDIAN` across peers if leverage outliers exist|
|**Re-Levered Industry Beta ($\beta_{\text{ind}}$)**|$\beta_u \left[1 + (1 - T)\left(D_{\text{ind}} / E_{\text{ind}}\right)\right]$|Uses company jurisdiction $T$ and aggregate industry $D/E$|
|**Annualized Industry Alpha**|$\left(\bar{r}_{\text{stock}} - \beta_{\text{vs-sector}} \cdot \bar{r}_{\text{ind}}\right) \times 12$|Monthly returns; replace $12$ with $52$ for weekly returns|

#### 2. Growth, Margins, Profitability & Tax

|**Derived Value**|**Formula**|**Notes / Spreadsheet Equivalent**|
|---|---|---|
|**YoY Growth / `%Δ` ($g_{\text{YoY}}$)**|$\frac{X_t - X_{t-1}}{\operatorname{abs}(X_{t-1})}$|For Revenue, EBIT, FCF, Peer Revenue; flag if $X_{t-1} \le 0$|
|**Aggregate Industry Revenue ($\text{Rev}_{\text{ind},t}$)**|$\sum_{j=1}^{m} \text{Revenue}_{j,t}$|Sum across peers for each period (skip if using a published series)|
|**Industry YoY Revenue Growth**|$\frac{\text{Rev}_{\text{ind},t} - \text{Rev}_{\text{ind},t-1}}{\text{Rev}_{\text{ind},t-1}}$|Used in fundamental sensitivity slopes|
|**CAGR ($n$ years)**|$\left(\frac{X_t}{X_{t-n}}\right)^{1/n} - 1$|Requires both $X_t$ and $X_{t-n}$ positive|
|**Real Growth Rate ($g_{\text{real}}$)**|$\frac{1 + g_{\text{nominal}}}{1 + \text{inflation}} - 1$|Quick approximation: $g_{\text{nominal}} - \text{inflation}$|
|**Effective Tax Rate ($T_{\text{eff}}$)**|$\frac{\text{Income Tax Expense}}{\text{Pre-Tax Income (EBT)}}$|Take 3-yr median; compare against statutory $T$ (skip loss years)|
|**NOPAT**|$\text{EBIT} \times (1 - T)$|After-tax operating profit|
|**EBITDA**|$\text{EBIT} + \text{D\&A}$|Compute for company and each peer|
|**Operating Margin**|$\frac{\text{EBIT}}{\text{Revenue}}$|Take 3-yr median for projections|
|**Net Margin**|$\frac{\text{Net Income}}{\text{Revenue}}$|Take 3-yr median for projections|
|**Average Balance ($\bar{B}_t$)**|$\frac{B_{t-1} + B_t}{2}$|Applies to Total Assets, Equity, and Total Debt|
|**Asset Turnover (ATO)**|$\frac{\text{Revenue}_t}{\bar{\text{Assets}}_t}$|Take 3-yr median for projections|
|**ROA**|$\frac{\text{Net Income}_t}{\bar{\text{Assets}}_t}$|Use ending $\text{Total Assets}_t$ inside the IGR equation below|
|**ROE**|$\frac{\text{Net Income}_t}{\bar{\text{Equity}}_t}$|Use ending $\text{Equity}_t$ inside the ending-equity SGR equation|
|**Payout Ratio & Retention Ratio ($b$)**|$\text{Payout} = \frac{\text{Dividends Paid}}{\text{Net Income}}, \quad b = 1 - \text{Payout}$|Clamp Payout to $[0, 1]$ if dividends exceed net income|
|**Invested Capital (IC)**|$\text{Total Debt} + \text{Total Equity} - \text{Cash}$|Subtract ST Investments too if treating them as excess cash|
|**ROIC**|$\frac{\text{NOPAT}}{\text{IC}}$|Best with $\bar{\text{IC}}_t$ (or ending $\text{IC}_t$ for simplicity)|
|**Internal Growth Rate (IGR)**|$\frac{\text{ROA}_{\text{end}} \times b}{1 - (\text{ROA}_{\text{end}} \times b)}$|Max asset growth without outside debt or equity|
|**Sustainable Growth Rate (SGR)**|$\frac{\text{ROE}_{\text{end}} \times b}{1 - (\text{ROE}_{\text{end}} \times b)}$|Or $\text{ROE}_{\text{beg}} \times b$ when using beginning-of-year equity|

#### 3. Balance Sheet, Debt, Working Capital & Industry WACC

|**Derived Value**|**Formula**|**Notes / Spreadsheet Equivalent**|
|---|---|---|
|**Total Debt ($D$)**|$\text{ST Debt} + \text{LT Debt}$|Include current portion of LT debt and leases if reported; same for peers|
|**Cash & Marketable Securities**|$\text{Cash \& Equivalents} + \text{ST Investments}$|Used in Cash/TL and non-cash working capital|
|**Net Debt**|$D - \text{Cash \& Equivalents}$|Optionally subtract ST Investments (stay consistent with DCF bridge)|
|**Change in Cash ($\Delta\text{Cash}$)**|$\text{Cash}_t - \text{Cash}_{t-1}$|Balance sheet delta (or CFS Net Change in Cash excl. FX)|
|**Tangible Assets**|$\text{Total Assets} - \text{Goodwill}$|Optionally also subtract other intangibles|
|**Working Capital (WC)**|$\text{Current Assets} - \text{Current Liabilities}$|Standard accounting WC — used **only** for Altman Z ($X_1$)|
|**Non-Cash Working Capital ($\text{NWC}_{\text{op}}$)**|$(\text{CA} - \text{Cash} - \text{ST Inv}) - (\text{CL} - \text{ST Debt})$|Strips out financing/cash items before measuring $\Delta\text{NWC}$|
|**Change in NWC ($\Delta\text{NWC}_t$)**|$\text{NWC}_{\text{op},t} - \text{NWC}_{\text{op},t-1}$|Positive value = cash absorbed into operations|
|**Peer Debt-to-Equity ($D_j / E_j$)**|$\frac{D_j}{\text{Market Cap}_j}$|Used to unlever each peer's beta|
|**Industry $D/E$ & Capital Weights**|$D_{\text{ind}} = \sum D_j,\; E_{\text{ind}} = \sum \text{Market Cap}_j$|$w_E = \frac{E_{\text{ind}}}{D_{\text{ind}} + E_{\text{ind}}},\; w_D = \frac{D_{\text{ind}}}{D_{\text{ind}} + E_{\text{ind}}},\; D/E_{\text{ind}} = \frac{D_{\text{ind}}}{E_{\text{ind}}}$|
|**Debt Due in 1–2 Years**|$\text{Principal}_{\text{Yr 1}} + \text{Principal}_{\text{Yr 2}}$|Pulled from latest debt maturity footnote|
|**Effective Borrowing Rate ($r_{\text{eff}}$)**|$\frac{\text{Interest Expense}_t}{\bar{D}_t}$|Compute for company (fallback $r_{\text{current}}$) and debt-carrying peers|
|**Industry Credit Spread ($\text{CS}_{\text{ind}}$)**|$\max\left(0,\; \text{Median}(r_{\text{eff},j}) - R_f\right)$|Floored at zero so pre-tax cost of debt is never below $R_f$|
|**Industry Cost of Equity ($K_e$)**|$R_f + \beta_{\text{ind}} \times \text{ERP}$|In same currency as $R_f$|
|**Industry After-Tax Cost of Debt ($K_d$)**|$(R_f + \text{CS}_{\text{ind}}) \times (1 - T)$|Reflects current rate environment|
|**Industry WACC ($\text{WACC}_{\text{ind}}$)**|$w_E K_e + w_D K_d$|Hurdle rate for DCF and Economic Spread|

#### 4. Cash Flow, Reinvestment & Conversion

|**Derived Value**|**Formula**|**Notes / Spreadsheet Equivalent**|
|---|---|---|
|**Free Cash Flow (FCF)**|$\text{OCF} - \text{CapEx}$|Compute for company and each peer|
|**Unlevered FCF (FCFF)**|$\text{OCF} + \text{Interest Expense}(1 - T) - \text{CapEx}$|Omit the interest add-back if IFRS filer puts interest paid in Financing CF. Cross-check: $\text{NOPAT} + \text{D\&A} - \text{CapEx} - \Delta\text{NWC}$|
|**FCF Margin**|$\frac{\text{FCF}}{\text{Revenue}}$|Take 3-yr median for projections; compute for peers|
|**SBC-Adjusted FCF**|$\text{OCF} - \text{CapEx} - \text{SBC}$|Adjusts for equity-based employee dilution|
|**Net Shares Issued**|$\text{Gross Shares Issued} - \text{Share Buybacks}$|Positive = net equity raised; negative = net buybacks|
|**Organic Cash Generated**|$\Delta\text{Cash} - \text{Net Debt Issued} - \text{Net Shares Issued} + \text{Dividends Paid}$|Equivalent to $\Delta\text{Cash} - \text{Net Debt Issued} - \text{Gross Shares Issued} + \text{Buybacks} + \text{Dividends}$|
|**Reinvestment**|$(\text{CapEx} - \text{D\&A}) + \Delta\text{NWC}$|Net capital reinvested into operations|
|**Reinvestment Rate**|$\frac{\text{Reinvestment}}{\text{NOPAT}}$|Use 3–5 yr average/sum to smooth lumpy CapEx|
|**Cash Conversion Ratio**|$\frac{\text{FCF}}{\text{Net Income}}$|Average over 3–5 yrs (or sum FCF / sum Net Income)|
|**Operating Cash Conversion**|$\frac{\text{OCF}}{\text{Net Income}}$|Pre-CapEx conversion check|
|**SBC-Adjusted Cash Conversion**|$\frac{\text{SBC-Adjusted FCF}}{\text{Net Income}}$|Removes SBC inflation of FCF|
|**Organic Cash Ratio**|$\frac{\text{Organic Cash Generated}}{\text{Net Income}}$|Checks bank balance growth excl. financing|
|**Self-Funding Ratio**|$\frac{\text{OCF}}{\text{CapEx} + \text{Dividends Paid}}$|Working capital already included in OCF|

#### 5. Balance Sheet, Coverage & Leverage Ratios

|**Derived Value**|**Formula**|**Notes**|
|---|---|---|
|**CA/TL Ratio**|$\frac{\text{Current Assets}}{\text{Total Liabilities}}$|Full-liability liquidity check|
|**Cash/TL Ratio**|$\frac{\text{Cash} + \text{ST Investments}}{\text{Total Liabilities}}$|Cash-only fallback|
|**Interest Coverage Ratio (ICR)**|$\frac{\text{EBIT}}{\text{Interest Expense}}$|Undefined / optimal if zero interest expense|
|**Cash ICR**|$\frac{\text{OCF}}{\text{Cash Interest Paid}}$|Cash-basis debt service check|
|**Net Debt Payback Years**|$\frac{\text{Net Debt}}{\text{FCF}}$|Negative = net cash position|
|**1-Year Maturity Ratio**|$\frac{\text{Debt Due in Yr 1}}{\text{Cash} + \text{FCF}}$|Uses current portion of LT debt + ST debt|
|**24-Month Maturity Wall**|$\frac{\text{Debt Due in 1–2 Yrs}}{\text{Cash} + \text{FCF}_1 + \text{FCF}_2}$|Uses projected Years 1–2 FCF|
|**Debt/Assets & Asset Haircut Buffer**|$\frac{D}{\text{Total Assets}}, \quad 1 - \frac{D}{\text{Total Assets}}$|Also compute Tangible Debt/Assets $= D / \text{Tangible Assets}$|
|**Debt/EBITDA**|$\frac{D}{\text{EBITDA}}$|Compute for company and each peer|
|**Relative Leverage**|$\frac{\text{Company } D/\text{EBITDA}}{\text{Peer Median } D/\text{EBITDA}}$|Skip if peer median EBITDA $\le 0$|

#### 6. Statistical, Sensitivity & Peer Comparison Metrics

|**Derived Value**|**Formula**|**Notes / Spreadsheet Equivalent**|
|---|---|---|
|**Coefficient of Variation ($\text{CV}_{\text{FCF}}$)**|$\frac{\text{STDEV.S}(\text{FCF})}{\text{AVERAGE}(\text{FCF})}$|Meaningful only when mean FCF is positive|
|**FCF Margin Volatility**|$\text{STDEV.S}(\text{FCF Margin}_{1..n})$|Expressed in percentage points (pp)|
|**Growth Volatility**|$\text{STDEV.S}(g_{\text{YoY},1..n})$|Compute separately for Revenue and EBIT (in pp)|
|**Operating Margin Volatility**|$\text{STDEV.S}(\text{Operating Margin}_{1..n})$|Expressed in pp|
|**Industry Sensitivity Slope**|$\text{SLOPE}(\%\Delta X_{\text{co}},\, \%\Delta \text{Rev}_{\text{ind}})$|Run with $X =$ FCF, Revenue, and EBIT|
|**Degree of Operating Leverage (DOL)**|$\frac{\%\Delta\text{EBIT}}{\%\Delta\text{Revenue}}$|Use 3–5 yr median or slope of YoY % changes|
|**Percentile Rank (0–100)**|$\text{PERCENTRANK.INC}(\text{Cohort}, \text{Value}) \times 100$|Cohort = company + 5–10 peers|
|**Relative Growth Gap**|$\text{Co. YoY Rev Growth} - \text{Peer Median YoY Rev Growth}$|In percentage points|
|**Operating Margin Spread**|$\text{Co. Operating Margin} - \text{Peer Median Operating Margin}$|In percentage points|
|**Economic Spread**|$\text{ROIC} - \text{WACC}_{\text{ind}}$|Positive = value creation|
|**Competitiveness Score**|$\text{AVERAGE}(\text{PctRank}_{\text{Growth}},\; \text{PctRank}_{\text{Margin}},\; \text{PctRank}_{\text{EconSpread}})$|0–100 composite|
|**Growth Alignment Gap**|$\text{FCF CAGR}_{3–5\text{yr}} - \text{Rev CAGR}_{3–5\text{yr}}$|In percentage points|
|**IGR Gap / Growth Gap vs. Market**|$\text{IGR} - g_{\text{target}}$ _(and inverse: $\text{Peer Median Rev Growth} - \text{IGR}$)_|In percentage points|
|**FCF Margin vs. Peers**|$\text{Co. FCF Margin} - \text{Peer Median FCF Margin}$|In percentage points|

#### 7. Projections, DCF, Stress Tests & Altman Z Components

To avoid spreadsheet circular references when rolling **Assets**, **Revenue**, and **Net Income** forward together under constant efficiency, define $k = b \times \text{Median Net Margin}_{3\text{yr}} \times \text{Median ATO}_{3\text{yr}}$ and step year by year for $t = 1 \text{ to } 5$:

| **Derived Value**                           | **Formula**                                                                                                                                                                                    | **Notes**                                                                                                                     |
| ------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| **Projected Assets ($A_t$)**                | $A_{t-1} \times \frac{1 + k/2}{1 - k/2}$                                                                                                                                                       | Exact closed form matching average-asset ATO (or use $A_{t-1} / (1 - \text{ROA}_{\text{end}} \cdot b)$ with ending-asset ATO) |
| **Projected Revenue ($R_t$)**               | $\frac{A_{t-1} + A_t}{2} \times \text{Median ATO}_{3\text{yr}}$                                                                                                                                | Or $A_t \times \text{ATO}_{\text{end}}$ if ending-asset basis                                                                 |
| **Projected Earnings ($\text{NI}_t$)**      | $R_t \times \text{Median Net Margin}_{3\text{yr}}$                                                                                                                                             | Constant-efficiency net profit                                                                                                |
| **Projected Dividends ($\text{Div}_t$)**    | $\max\left(0,\; \text{NI}_t \times (1 - b)\right)$                                                                                                                                             | Check: $A_t - A_{t-1} = \text{NI}_t - \text{Div}_t$                                                                           |
| **Projected EBIT ($\text{EBIT}_t$)**        | $R_t \times \text{Median Operating Margin}_{3\text{yr}}$                                                                                                                                       | Feeds Rate-Shock ICR                                                                                                          |
| **Projected D&A ($\text{D\&A}_t$)**         | $R_t \times \text{Median}(\text{D\&A} / \text{Revenue})_{3\text{yr}}$                                                                                                                          | Keeps D&A proportional to scale                                                                                               |
| **Projected EBITDA ($\text{EBITDA}_t$)**    | $\text{EBIT}_t + \text{D\&A}_t$                                                                                                                                                                | Feeds Future Leverage ($\text{Debt}_t / \text{EBITDA}_t$)                                                                     |
| **Projected FCF — Method A**                | $R_t \times \text{Median FCF Margin}_{3\text{yr}}$                                                                                                                                             | Constant-margin top-down forecast                                                                                             |
| **Projected FCF — Method B**                | $g_{\text{FCF}} = \text{Reinvestment Rate} \times \text{ROIC},\quad \text{FCF}_t = \text{FCF}_0(1 + g_{\text{FCF}})^t$                                                                         | Bottom-up capital-efficiency forecast                                                                                         |
| **Method Divergence**                       | $\operatorname{abs}\left(\text{CAGR}(\text{FCF}_{\text{Method A},0..5}) - g_{\text{FCF, Method B}}\right)$                                                                                     | Flags margin vs. reinvestment mismatch                                                                                        |
| **Projected Debt ($\text{Debt}_t$)**        | $\max\left(0,\; \text{Debt}_{t-1} - p \times \text{Projected FCF}_t\right)$                                                                                                                    | Set $p = 0$ for no-paydown stress test                                                                                        |
| **Avg Projected FCF & 5-Yr Debt Reduction** | $\frac{1}{5}\sum_{t=1}^{5} \text{FCF}_t, \quad \frac{\text{Debt}_0 - \text{Debt}_5}{\text{Debt}_0}$                                                                                            | Debt reduction fraction over 5 yrs                                                                                            |
| **Projected FCFF ($\text{FCFF}_t$)**        | $\text{FCFF}_0 (1 + g)^t$                                                                                                                                                                      | Years $t = 1 \text{ to } 5$                                                                                                   |
| **Terminal Value ($\text{TV}_5$) & PV**     | $\text{TV}_5 = \frac{\text{FCFF}_5 (1 + g_\infty)}{\text{WACC}_{\text{ind}} - g_\infty}, \quad \text{PV}(\text{TV}_5) = \frac{\text{TV}_5}{(1 + \text{WACC}_{\text{ind}})^5}$                  | Terminal Spread $= \text{WACC}_{\text{ind}} - g_\infty$                                                                       |
| **Enterprise Value (EV)**                   | $\sum_{t=1}^{5} \frac{\text{FCFF}_t}{(1 + \text{WACC}_{\text{ind}})^t} + \text{PV}(\text{TV}_5)$                                                                                               | TV Share of EV $= \text{PV}(\text{TV}_5) / \text{EV}$                                                                         |
| **Equity Value & Intrinsic Value/Share**    | $\text{EqVal} = \text{EV} - D_0 - \text{Minority Int.}_0 + \text{Cash}_0, \quad \text{IV} = \frac{\text{EqVal}}{\text{Diluted Shares}}$                                                        | Margin of Safety $= (\text{IV} - P_0) / \text{IV}$                                                                            |
| **Rate-Shock Interest & ICR**               | $\text{Int}_{\text{shock},t} = \text{Debt}_t \times (r_{\text{current}} + 0.02), \quad \text{ICR}_{\text{shock},t} = \frac{\text{EBIT}_t}{\text{Int}_{\text{shock},t}}$                        | Tests +2.0 pp borrowing jump                                                                                                  |
| **Stressed Earnings & Downside Impact**     | $\text{NI}_{\text{stress},t} = \text{NI}_t - 0.02 \times R_t \times (1 - T)$                                                                                                                   | Impact $= (\text{NI}_{\text{stress},t} - \text{NI}_t) / \text{NI}_t$ (holds interest fixed)                                   |
| **Altman Z-Score Ratios ($X_1..X_5$)**      | $X_1 = \frac{\text{WC}}{\text{TA}},\; X_2 = \frac{\text{RE}}{\text{TA}},\; X_3 = \frac{\text{EBIT}}{\text{TA}},\; X_4 = \frac{\text{MktCap}}{\text{TL}},\; X_5 = \frac{\text{Rev}}{\text{TA}}$ | $Z = 1.2X_1 + 1.4X_2 + 3.3X_3 + 0.6X_4 + 1.0X_5$                                                                              |

---

# Analysis Workflow & Measures

These benchmarks are calibrated for **non-financial operating companies** (banks and insurers require sector-specific ratios) and express rates relative to the local risk-free yield ($R_f$) or inflation so the same ranges apply across any currency.

  

## 1. Market Analysis

### 1. Industry Independence

Measures the share of a stock's return variance (or revenue growth variance) **not** driven by its industry. Higher scores indicate company-specific growth drivers.

  

$$\text{Industry Independence Score} = 1 - R^2 = 1 - \left[\text{CORREL}(r_{\text{stock}},\, r_{\text{industry}})\right]^2$$

- **Optimal:** Above 0.75
    
- **Comfortable:** 0.50 to 0.75
    
- **Sensitive:** 0.25 to 0.49 _(below 0.40, sector moves largely dominate)_
    
- **Horrible:** Below 0.25
    

Needed because a collapsing company in a booming sector also scores high on independence; this confirms the stock's independent movement is **positive** (also runnable on YoY revenue growth vs. peer median revenue growth).

  

$$\text{Annualized Industry Alpha} = \left(\bar{r}_{\text{stock}} - \beta_{\text{ind}} \times \bar{r}_{\text{industry}}\right) \times 12$$

- **Optimal:** Above +4% per year
    
- **Comfortable:** 0% to +4% per year
    
- **Sensitive:** −4% to −0.1% per year
    
- **Horrible:** Below −4% per year
    

### 2. Portfolio Diversification

Measures the average co-movement across all holdings in your portfolio weighted by position size (lower values mean holdings react independently to shocks).

  

$$\bar{r}_w = \frac{\sum_{i \neq j} w_i w_j \, r_{ij}}{\sum_{i \neq j} w_i w_j}$$

- **Optimal:** Below 0.20
    
- **Comfortable:** 0.20 to 0.35
    
- **Sensitive:** 0.36 to 0.65
    
- **Horrible:** Above 0.65
    

Provides a matrix-free portfolio check comparing weighted standalone volatility to total portfolio volatility—catching hidden risk cancellation or concentration.

  

$$\text{Diversification Ratio (DR)} = \frac{\sum_{i=1}^{N} w_i \sigma_i}{\sigma_p}$$

- **Optimal:** Above 1.70
    
- **Comfortable:** 1.40 to 1.70
    
- **Sensitive:** 1.15 to 1.39
    
- **Horrible:** 1.00 to 1.14 _(1.00 means zero diversification)_
    

Needed before buying a new stock to confirm whether it reduces or increases overall portfolio correlation.

  

$$\text{Candidate Correlation} = \text{CORREL}\left(r_{\text{candidate}},\, r_{\text{portfolio}}\right)$$

- **Optimal:** Below 0.15 _(zero or negative adds hedge value)_
    
- **Comfortable:** 0.15 to 0.35
    
- **Sensitive:** 0.36 to 0.65
    
- **Horrible:** Above 0.65
    

### 3. Market Competitiveness

Summarizes overall peer standing by averaging the stock's 0–100 percentile rank across growth, margin, and capital-return spreads against 5–10 direct competitors.

  

$$\text{Competitiveness Score} = \text{AVG}\left(\text{PctRank}_{\text{Growth Gap}},\; \text{PctRank}_{\text{Margin Spread}},\; \text{PctRank}_{\text{Economic Spread}}\right)$$

- **Optimal:** 75th to 100th percentile
    
- **Comfortable:** 50th to 74th percentile
    
- **Sensitive:** 25th to 49th percentile
    
- **Horrible:** Below 25th percentile
    

Needed to separate genuine market-share gains from simply riding an expanding market (pair with multi-year consistency rather than one spike year).

  

$$\text{Relative Growth Gap} = \text{Company YoY Rev Growth} - \text{Peer Median YoY Rev Growth}$$

- **Optimal:** Above +5.0 pp
    
- **Comfortable:** 0 to +5.0 pp
    
- **Sensitive:** −5.0 to −0.1 pp
    
- **Horrible:** Below −5.0 pp
    

Needed to confirm pricing power and cost advantage relative to direct competitors—growth without margin spread often means buying revenue with discounts.

  

$$\text{Operating Margin Spread} = \text{Company Operating Margin} - \text{Peer Median Operating Margin}$$

- **Optimal:** Above +5.0 pp
    
- **Comfortable:** 0 to +5.0 pp
    
- **Sensitive:** −5.0 to −0.1 pp
    
- **Horrible:** Below −5.0 pp
    

Needed to verify whether the company's competitive edge creates real economic value above the industry's required cost of capital.

  

$$\text{Economic Spread} = \frac{\text{EBIT}(1 - T)}{\text{Total Debt} + \text{Total Equity} - \text{Cash}} - \text{WACC}_{\text{ind}}$$

- **Optimal:** Above +5.0 pp
    
- **Comfortable:** +1.0 to +5.0 pp
    
- **Sensitive:** −2.0 to +0.9 pp
    
- **Horrible:** Below −2.0 pp _(destroying capital on new investment)_
    

### 4. Industry Cash Flow Discount Rate (Industry WACC)

Estimates the blended annual return hurdle demanded by equity and debt investors across the industry, anchored to the local 10-year government bond yield ($R_f$). Stated as a **spread above $R_f$** because absolute yields vary by currency; lower spreads reflect stabler, lower-risk industries.

  

$$\text{WACC}_{\text{ind}} = \left(\frac{E}{D + E}\right) K_e + \left(\frac{D}{D + E}\right) K_d$$

- **Optimal:** $R_f + 1.5\%$ to $R_f + 3.5\%$ _(low-risk, stable sector)_
    
- **Comfortable:** $R_f + 3.6\%$ to $R_f + 5.5\%$
    
- **Sensitive:** $R_f + 5.6\%$ to $R_f + 8.0\%$ _(cyclical or capital-intensive sector)_
    
- **Horrible:** Above $R_f + 8.0\%$ _(punishing risk hurdle / distressed sector)_
    

Needed to derive the equity-return input ($K_e$) and confirm whether sector volatility ($\beta_{\text{ind}}$) is exaggerating equity risk (ranges assume ~4.5%–5.5% ERP).

  

$$K_e = R_f + \beta_{\text{ind}} \times \text{ERP} \quad \text{where} \quad \beta_{\text{ind}} = \beta_u\left[1 + (1 - T)(D/E_{\text{ind}})\right]$$

- **Optimal:** $R_f + 2.5\%$ to $R_f + 4.5\%$ ($\beta_{\text{ind}}$ below 0.85)
    
- **Comfortable:** $R_f + 4.6\%$ to $R_f + 6.5\%$ ($\beta_{\text{ind}}$ 0.85 to 1.20)
    
- **Sensitive:** $R_f + 6.6\%$ to $R_f + 8.5\%$ ($\beta_{\text{ind}}$ 1.21 to 1.55)
    
- **Horrible:** Above $R_f + 8.5\%$ ($\beta_{\text{ind}}$ above 1.55)
    

Needed to capture today's borrowing conditions and sector credit risk inside WACC (floor the proxy borrowing rate above $R_f$ so stale fixed-rate debt does not distort refinancing cost; ranges below measure pre-tax credit spread $\text{CS}_{\text{ind}}$).

  

$$K_d = \left(R_f + \text{CS}_{\text{ind}}\right) \times (1 - T)$$

- **Optimal:** $\text{CS}_{\text{ind}}$ below 1.25% _(investment grade)_
    
- **Comfortable:** $\text{CS}_{\text{ind}}$ 1.25% to 2.50%
    
- **Sensitive:** $\text{CS}_{\text{ind}}$ 2.51% to 4.50% _(high-yield territory)_
    
- **Horrible:** $\text{CS}_{\text{ind}}$ above 4.50% _(stressed credit pricing)_
    

## 2. Financial Reporting Analysis

### 1. Current Assets to Total Liabilities Ratio

Tests whether liquid short-term assets alone could extinguish **every** short-term and long-term liability on the balance sheet.

  

$$\text{CA/TL} = \frac{\text{Current Assets}}{\text{Total Liabilities}}$$

- **Optimal:** 1.20 or higher
    
- **Comfortable:** 0.70 to 1.19
    
- **Sensitive:** 0.30 to 0.69
    
- **Horrible:** Below 0.30
    

Needed when CA/TL looks thin or heavily loaded with slow-moving inventory and unpaid receivables, stripping coverage down to immediately spendable cash.

  

$$\text{Cash/TL} = \frac{\text{Cash} + \text{Short-Term Investments}}{\text{Total Liabilities}}$$

- **Optimal:** 0.50 or higher
    
- **Comfortable:** 0.25 to 0.49
    
- **Sensitive:** 0.10 to 0.24
    
- **Horrible:** Below 0.10
    

### 2. Can the Company Afford Its Current Debt?

Measures how many times operating earnings cover annual interest charges—the primary check for short-term debt serviceability.

  

$$\text{ICR} = \frac{\text{EBIT}}{\text{Interest Expense}}$$

- **Optimal:** Above 8.0× _(or net interest income / zero debt)_
    
- **Comfortable:** 5.0× to 8.0×
    
- **Sensitive:** 2.0× to 4.9×
    
- **Horrible:** Below 2.0× _(critical buffer loss below 1.5×)_
    

Needed because accounting EBIT can overstate actual cash available to pay lenders when earnings are tied up in working capital.

  

$$\text{Cash ICR} = \frac{\text{Operating Cash Flow}}{\text{Interest Paid}}$$

- **Optimal:** Above 10.0×
    
- **Comfortable:** 5.0× to 10.0×
    
- **Sensitive:** 2.0× to 4.9×
    
- **Horrible:** Below 2.0×
    

Needed to check **principal** affordability—whether the business can realistically pay off net debt rather than merely servicing interest forever.

  

$$\text{Net Debt Payback Years} = \frac{\text{Total Debt} - \text{Cash \& Equivalents}}{\text{Free Cash Flow}}$$

- **Optimal:** Below 0 (net cash) to 1.5 years
    
- **Comfortable:** 1.6 to 3.0 years
    
- **Sensitive:** 3.1 to 5.0 years
    
- **Horrible:** Above 5.0 years _(or negative FCF with positive net debt)_
    

Needed to flag immediate refinancing risk if a large debt tranche matures within the next 12 months when interest rates may be unfavorable.

  

$$\text{1-Year Maturity Ratio} = \frac{\text{Short-Term Debt (due within 12 months)}}{\text{Cash} + \text{Annual FCF}}$$

- **Optimal:** Below 0.30
    
- **Comfortable:** 0.30 to 0.60
    
- **Sensitive:** 0.61 to 1.00
    
- **Horrible:** Above 1.00 _(forced refinancing or share issuance)_
    

### 3. Would the Company Need Debt to Grow?

Checks whether core operating cash flow fully funds both capital expenditures and shareholder dividends without tapping outside capital.

  

$$\text{Self-Funding Ratio} = \frac{\text{Operating Cash Flow}}{\text{CapEx} + \text{Dividends Paid}}$$

- **Optimal:** Above 1.50×
    
- **Comfortable:** 1.00× to 1.50×
    
- **Sensitive:** 0.70× to 0.99×
    
- **Horrible:** Below 0.70×
    

Needed to measure the maximum **accounting** asset growth achievable with zero external debt or equity, benchmarked against the company's target or peer growth rate.

  

$$\text{IGR Gap} = \text{IGR} - \text{Target or Industry Growth} \quad \text{where} \quad \text{IGR} = \frac{\text{ROA} \times b}{1 - (\text{ROA} \times b)}$$

- **Optimal:** Above +3.0 pp
    
- **Comfortable:** 0 to +3.0 pp
    
- **Sensitive:** −3.0 to −0.1 pp
    
- **Horrible:** Below −3.0 pp
    

### 4. Is Growth Converting into Cash in the Bank?

Shows what fraction of reported accounting profit translates into spendable free cash flow (average over 3–5 years to smooth timing noise).

  

$$\text{Cash Conversion Ratio} = \frac{\text{Free Cash Flow}}{\text{Net Income}}$$

- **Optimal:** Above 1.00
    
- **Comfortable:** 0.85 to 1.00
    
- **Sensitive:** 0.60 to 0.84
    
- **Horrible:** Below 0.60 _(or negative FCF alongside positive profit)_
    

Needed to distinguish whether low FCF conversion comes from heavy growth CapEx (potentially good) versus poor receivables/inventory collection (red flag).

  

$$\text{Operating Cash Conversion} = \frac{\text{Operating Cash Flow}}{\text{Net Income}}$$

- **Optimal:** Above 1.15
    
- **Comfortable:** 0.95 to 1.15
    
- **Sensitive:** 0.75 to 0.94
    
- **Horrible:** Below 0.75
    

Needed to confirm that top-line expansion scales real cash generation rather than eroding cash margins over a multi-year window.

  

$$\text{Growth Alignment Gap} = \text{3–5 yr FCF CAGR} - \text{3–5 yr Revenue CAGR}$$

- **Optimal:** Above +2.0 pp
    
- **Comfortable:** −1.0 to +2.0 pp
    
- **Sensitive:** −5.0 to −1.1 pp
    
- **Horrible:** Below −5.0 pp
    

Needed for companies paying employees heavily in equity (especially US tech), preventing share dilution from inflating reported FCF.

  

$$\text{SBC-Adjusted Cash Conversion} = \frac{\text{OCF} - \text{CapEx} - \text{Share-Based Compensation}}{\text{Net Income}}$$

- **Optimal:** Above 0.90
    
- **Comfortable:** 0.70 to 0.90
    
- **Sensitive:** 0.45 to 0.69
    
- **Horrible:** Below 0.45
    

Needed to strip out financing inflows (loans or new stock sales) and confirm the bank balance grows organically from business operations.

  

$$\text{Organic Cash Ratio} = \frac{\Delta\text{Cash} - \text{Net Debt Issued} - \text{Net Shares Issued} + \text{Dividends} + \text{Buybacks}}{\text{Net Income}}$$

- **Optimal:** Above 1.00
    
- **Comfortable:** 0.80 to 1.00
    
- **Sensitive:** 0.50 to 0.79
    
- **Horrible:** Below 0.50
    

### 5. Free Cash Flow Stability & Industry Sensitivity

Measures the relative year-to-year dispersion of Free Cash Flow across 5–10 years; lower values indicate steadier, more forecastable cash generation.

  

$$\text{CV}_{\text{FCF}} = \frac{\text{STDEV}(\text{FCF})}{\text{MEAN}(\text{FCF})}$$

- **Optimal:** Below 0.15
    
- **Comfortable:** 0.15 to 0.25
    
- **Sensitive:** 0.26 to 0.50
    
- **Horrible:** Above 0.50 _(or negative mean FCF)_
    

Needed as a fallback whenever mean FCF is negative or near zero, preventing division by zero or wildly distorted CV ratios.

  

$$\text{FCF Margin Volatility} = \text{STDEV}\left(\frac{\text{FCF}}{\text{Revenue}}\right)$$

- **Optimal:** Below 2.0 pp
    
- **Comfortable:** 2.0 to 4.0 pp
    
- **Sensitive:** 4.1 to 8.0 pp
    
- **Horrible:** Above 8.0 pp
    

Measures how sharply the company's FCF swings for every 1% change in total industry revenue ("fundamental FCF beta").

  

$$\text{FCF Sensitivity} = \text{SLOPE}\left(\%\Delta\text{Company FCF},\; \%\Delta\text{Industry Revenue}\right)$$

- **Optimal:** Below 0.60
    
- **Comfortable:** 0.60 to 1.10
    
- **Sensitive:** 1.11 to 2.00
    
- **Horrible:** Above 2.00
    

### 6. Discounted Cash Flow (DCF) Using Market Analysis (4)

Calculates intrinsic value per share by discounting 5 years of Unlevered Free Cash Flow ($\text{FCFF}$) plus Terminal Value at $\text{WACC}_{\text{ind}}$, evaluated via **Margin of Safety** against today's share price.

  

$$\text{Margin of Safety} = \frac{\text{Intrinsic Value/Share} - \text{Current Price}}{\text{Intrinsic Value/Share}}$$

_(where $\text{EV} = \sum_{t=1}^{5}\frac{\text{FCFF}_t}{(1+\text{WACC}_{\text{ind}})^t} + \frac{\text{TV}_5}{(1+\text{WACC}_{\text{ind}})^5}$ and $\text{Intrinsic Value/Share} = \frac{\text{EV} - \text{Debt} - \text{Minority Interest} + \text{Cash}}{\text{Diluted Shares}}$)_

  

- **Optimal:** Above +30%
    
- **Comfortable:** +15% to +30%
    
- **Sensitive:** −10% to +14.9% _(little error cushion)_
    
- **Horrible:** Below −10% _(overvalued vs. base-case cash flows)_
    

Needed to check how heavily the valuation leans on unprovable post-Year-5 assumptions rather than visible near-term cash flows.

  

$$\text{TV Share of EV} = \frac{\text{TV}_5 / (1 + \text{WACC}_{\text{ind}})^5}{\text{EV}}$$

- **Optimal:** Below 55%
    
- **Comfortable:** 55% to 70%
    
- **Sensitive:** 71% to 80%
    
- **Horrible:** Above 80%
    

Needed to verify the Gordon Growth denominator stays wide enough that small tweaks to $g_\infty$ or WACC do not cause wild swings in fair value (also ensure $g_\infty \le R_f$).

  

$$\text{Terminal Spread} = \text{WACC}_{\text{ind}} - g_\infty$$

- **Optimal:** Above 6.0 pp _(and $g_\infty$ at or below nominal GDP / $R_f$)_
    
- **Comfortable:** 4.0 to 6.0 pp
    
- **Sensitive:** 2.0 to 3.9 pp
    
- **Horrible:** Below 2.0 pp _(or $g_\infty$ exceeding $R_f$)_
    

### 7. Earnings / Revenue Stability & Industry Sensitivity

Measures growth consistency without penalizing fast-compounding companies the way raw CV does (compute separately for Revenue and EBIT).

  

$$\text{Growth Volatility} = \text{STDEV}\left(g_{\text{YoY}}\right)$$

- **Optimal:** Below 4.0 pp (Revenue) / Below 8.0 pp (EBIT)
    
- **Comfortable:** 4.0 to 8.0 pp (Revenue) / 8.0 to 15.0 pp (EBIT)
    
- **Sensitive:** 8.1 to 15.0 pp (Revenue) / 15.1 to 30.0 pp (EBIT)
    
- **Horrible:** Above 15.0 pp (Revenue) / Above 30.0 pp (EBIT)
    

Needed to spot businesses whose top line looks steady only because management cuts or swings margins unpredictably to hit targets.

  

$$\text{Operating Margin Volatility} = \text{STDEV}\left(\text{Operating Margin}\right)$$

- **Optimal:** Below 1.5 pp
    
- **Comfortable:** 1.5 to 3.0 pp
    
- **Sensitive:** 3.1 to 6.0 pp
    
- **Horrible:** Above 6.0 pp
    

Quantifies how directly swings in total industry revenue transmit into the company's own top line and operating profits.

  

$$\text{Revenue Sensitivity} = \text{SLOPE}\left(\%\Delta\text{Rev}_{\text{co}},\, \%\Delta\text{Rev}_{\text{ind}}\right) \quad \text{and} \quad \text{Earnings Sensitivity} = \text{SLOPE}\left(\%\Delta\text{EBIT}_{\text{co}},\, \%\Delta\text{Rev}_{\text{ind}}\right)$$

- **Optimal:** Below 0.50 (Revenue) / Below 0.80 (EBIT)
    
- **Comfortable:** 0.50 to 1.00 (Revenue) / 0.80 to 1.30 (EBIT)
    
- **Sensitive:** 1.01 to 1.50 (Revenue) / 1.31 to 2.20 (EBIT)
    
- **Horrible:** Above 1.50 (Revenue) / Above 2.20 (EBIT)
    

Needed to diagnose fixed-cost amplification—showing how violently a small sales downturn hits operating income regardless of the broader industry.

  

$$\text{DOL} = \frac{\%\Delta\text{EBIT}}{\%\Delta\text{Revenue}}$$

- **Optimal:** Below 1.5×
    
- **Comfortable:** 1.5× to 2.5×
    
- **Sensitive:** 2.6× to 4.0×
    
- **Horrible:** Above 4.0×
    

## 3. Projection & Future Outlook Analysis

### 1. Debt Reduction & Sustainability on Future Earnings / Assets

Rolls debt and book assets forward 5 years (using paydown fraction $p$, or $p = 0$ as a no-paydown stress test) to measure total debt reduction achieved over the horizon.

  

$$\text{Debt}_t = \max\left(0,\; \text{Debt}_{t-1} - p \times \text{FCF}_t\right), \quad \text{Assets}_t = \text{Assets}_{t-1} + (\text{Projected Net Income}_t - \text{Dividends}_t)$$

$$\text{5-Year Debt Reduction} = \frac{\text{Debt}_0 - \text{Debt}_5}{\text{Debt}_0}$$

- **Optimal:** 60% to 100% eliminated _(or starts net cash)_
    
- **Comfortable:** 30% to 59% reduced
    
- **Sensitive:** 1% to 29% reduced
    
- **Horrible:** 0% or rising debt
    

Needed to verify projected assets maintain enough equity buffer to absorb asset write-downs before insolvency (also rerun excluding Goodwill as Tangible Debt/Assets).

  

$$\text{Projected Debt/Assets}_t = \frac{\text{Debt}_t}{\text{Assets}_t} \quad \left(\text{Asset Haircut Buffer} = 1 - \frac{\text{Debt}_t}{\text{Assets}_t}\right)$$

- **Optimal:** Below 0.25 _(buffer above 75%)_
    
- **Comfortable:** 0.25 to 0.40 _(buffer 60% to 75%)_
    
- **Sensitive:** 0.41 to 0.60 _(buffer 40% to 59%)_
    
- **Horrible:** Above 0.60 _(buffer below 40%; Tangible Debt/Assets above 0.80 is high risk)_
    

Needed because asset book values can be stale; this checks whether future **cash-generating earnings** comfortably dwarf debt across the 5-year projection.

  

$$\text{Future Leverage} = \frac{\text{Debt}_t}{\text{Projected EBITDA}_t} \quad \text{and} \quad \frac{\text{Debt}_0}{\text{Avg Projected FCF}_{1..5}}$$

- **Optimal:** Below 1.5× EBITDA / Under 2.0 yrs FCF
    
- **Comfortable:** 1.5× to 2.5× EBITDA / 2.0 to 3.5 yrs FCF
    
- **Sensitive:** 2.6× to 3.5× EBITDA / 3.6 to 5.0 yrs FCF
    
- **Horrible:** Above 3.5× EBITDA / Above 5.0 yrs FCF
    

Needed to stress-test refinancing risk if borrowing costs jump 2 percentage points above current interest rates during the projection window.

  

$$\text{Rate-Shock ICR}_t = \frac{\text{EBIT}_t}{\text{Debt}_t \times (r_{\text{current}} + 2\%)}$$

- **Optimal:** Above 5.0×
    
- **Comfortable:** 2.5× to 5.0×
    
- **Sensitive:** 1.5× to 2.4×
    
- **Horrible:** Below 1.5×
    

### 2. Free Cash Flow Growth Projection (at Current Efficiencies)

Projects future FCF either top-down from constant margin (**Method A**) or bottom-up from reinvestment efficiency (**Method B**); ranges below measure **real annual FCF growth** (nominal $g_{\text{FCF}}$ minus local inflation) so inflation does not flatter weak businesses.

  

$$\text{Method A: } \text{FCF}_t = \text{Projected Revenue}_t \times \text{Median FCF Margin}_{3\text{yr}} \qquad \text{Method B: } g_{\text{FCF}} = \text{Reinvestment Rate} \times \text{ROIC}$$

- **Optimal:** Above +7.0% real/yr _(baseline FCF margin above 15%)_
    
- **Comfortable:** +3.0% to +7.0% real/yr _(FCF margin 8% to 15%)_
    
- **Sensitive:** 0% to +2.9% real/yr _(FCF margin 3% to 7.9%)_
    
- **Horrible:** Negative real growth _(or FCF margin below 3%)_
    

Needed as a sanity check between the top-down and bottom-up formulas; wide gaps warn that historical margins relied on temporarily low CapEx or working-capital luck.

  

$$\text{Method Divergence} = \left\vert{}g_{\text{FCF, Method A}} - g_{\text{FCF, Method B}}\right\vert{}$$

- **Optimal:** Below 2.0 pp
    
- **Comfortable:** 2.0 to 4.0 pp
    
- **Sensitive:** 4.1 to 7.0 pp
    
- **Horrible:** Above 7.0 pp
    

### 3. Earnings / Revenue Growth Projection (at Current Efficiencies)

Scales future sales and net profit while holding 3-year median Asset Turnover and Net Margin constant (matching the **Sustainable Growth Rate**, $\text{SGR} = \text{ROE} \times b$, when leverage also stays flat). Ranges use **real growth** (minus local inflation).

  

$$\text{Projected Revenue}_t = \text{Projected Total Assets}_t \times \text{Median Asset Turnover}_{3\text{yr}}$$

$$\text{Projected Earnings}_t = \text{Projected Revenue}_t \times \text{Median Net Margin}_{3\text{yr}}$$

- **Optimal:** Above +8.0% real/yr _(or SGR beating peer growth by +3.0 pp or more)_
    
- **Comfortable:** +3.0% to +8.0% real/yr _(or SGR 0 to +3.0 pp above peers)_
    
- **Sensitive:** 0% to +2.9% real/yr _(or SGR trailing peers by up to 3.0 pp)_
    
- **Horrible:** Negative real growth _(or SGR trailing peers by more than 3.0 pp)_
    

Needed so a single optimistic margin assumption does not distort the forecast—measuring how much projected earnings drop if Operating Margin slips by 2 percentage points.

  

$$\text{Downside Earnings Impact} = \frac{\text{Stressed Earnings}_t - \text{Base Earnings}_t}{\text{Base Earnings}_t}$$

- **Optimal:** Under 10% earnings drop
    
- **Comfortable:** 10% to 20% earnings drop
    
- **Sensitive:** 21% to 35% earnings drop
    
- **Horrible:** Above 35% earnings drop _(or flips to a loss)_
    

### 4. Likelihood of Requiring Debt (Relative to the Rest of the Market)

Aggregates the four peer-relative checks below (each scored 0, 1, or 2) into a single scorecard estimating how likely the company is to need outside borrowing or equity dilution.

  

$$\text{Debt-Need Score} = \sum_{k=1}^{4} \text{Score}_k \quad (\text{scale: } 0\text{ to }8)$$

- **Optimal:** 0 to 1 pt _(self-funded vs. market)_
    
- **Comfortable:** 2 to 3 pts
    
- **Sensitive:** 4 to 5 pts _(moderate borrowing/refinancing likely)_
    
- **Horrible:** 6 to 8 pts _(structurally dependent on external capital)_
    

Needed to check whether keeping pace with industry revenue growth exceeds what internal retained earnings can finance (0 pts if 0 or below, 1 pt for +0.1 to +3.0 pp, 2 pts above +3.0 pp).

  

$$\text{Growth Gap vs. Market} = \text{Peer Median Rev Growth} - \text{IGR}$$

- **Optimal:** Below −2.0 pp
    
- **Comfortable:** −2.0 to 0 pp
    
- **Sensitive:** +0.1 to +3.0 pp
    
- **Horrible:** Above +3.0 pp
    

Needed to compare cash-generation efficiency against direct competitors operating in the same cost environment (0 pts above 0, 1 pt for −3.0 to 0 pp, 2 pts below −3.0 pp).

  

$$\text{FCF Margin vs. Peers} = \text{Company FCF Margin} - \text{Peer Median FCF Margin}$$

- **Optimal:** Above +4.0 pp
    
- **Comfortable:** 0 to +4.0 pp
    
- **Sensitive:** −3.0 to −0.1 pp
    
- **Horrible:** Below −3.0 pp
    

Needed to see whether the balance sheet already carries heavier leverage than typical peers—tighter headroom raises future borrowing risk (0 pts below 0.8×, 1 pt for 0.8× to 1.2×, 2 pts above 1.2×).

  

$$\text{Relative Leverage} = \frac{\text{Company Debt/EBITDA}}{\text{Peer Median Debt/EBITDA}}$$

- **Optimal:** Below 0.5×
    
- **Comfortable:** 0.5× to 0.8×
    
- **Sensitive:** 0.81× to 1.2×
    
- **Horrible:** Above 1.2×
    

Needed to catch near-term refinancing cliffs over the next 2 years even when long-term leverage ratios look acceptable (0 pts below 0.5, 1 pt for 0.5 to 1.0, 2 pts above 1.0).

  

$$\text{24-Month Maturity Wall} = \frac{\text{Debt Due in 1–2 Years}}{\text{Cash} + \text{Projected FCF}_{1..2}}$$

- **Optimal:** Below 0.25
    
- **Comfortable:** 0.25 to 0.50
    
- **Sensitive:** 0.51 to 1.00
    
- **Horrible:** Above 1.00
    

Optional distress cross-check for **manufacturing and asset-heavy firms only** (skip for banks, insurers, and asset-light software), combining liquidity, retained earnings, profitability, equity cushion, and asset turnover into one solvency index.

  

$$\text{Altman Z} = 1.2 X_1 + 1.4 X_2 + 3.3 X_3 + 0.6 X_4 + 1.0 X_5$$

_(where $X_1 = \text{Working Capital/Assets}$, $X_2 = \text{Retained Earnings/Assets}$, $X_3 = \text{EBIT/Assets}$, $X_4 = \text{Market Cap/Total Liabilities}$, $X_5 = \text{Sales/Assets}$)_

- **Optimal:** Above 3.50 _(deep Safe Zone)_
    
- **Comfortable:** 3.00 to 3.50 _(Safe Zone; classic cutoff is 2.99)_
    
- **Sensitive:** 1.81 to 2.99 _(Grey Zone)_
    
- **Horrible:** Below 1.81 _(Distress Zone)_