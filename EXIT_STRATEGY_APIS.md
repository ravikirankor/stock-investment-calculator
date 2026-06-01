# Exit Strategy — Stop-Loss Level Calculation: API Research Notes

This document explains how the two exit signal values shown in the **Swing Trade strategy card** are computed, which APIs were evaluated, and why the final implementation uses Yahoo Finance instead of Finnhub for this specific feature.

---

## The Two Exit Signals

The Swing Trade strategy shows two data-driven exit triggers:

```
Exit If...
↓ Price closes below  50-day Moving Average   → $XXX.XX / €XXX.XX
↓ Price breaks        10-day Lowest Low        → $XXX.XX / €XXX.XX
```

Both require **historical daily OHLCV (Open / High / Low / Close / Volume) data** — not just a live quote.

---

## API 1 — Finnhub (existing, used for live quotes)

**Base URL:** `https://finnhub.io/api/v1`  
**Auth:** API key (user-provided, stored in app Settings)

### What was attempted

#### Historical candles endpoint
```
GET /stock/candle?symbol=NET&resolution=D&from=<unix_ts>&to=<unix_ts>&token=<key>
```
Expected response shape:
```json
{ "s": "ok", "c": [...closes], "l": [...lows], "h": [...highs], "t": [...timestamps] }
```
**Result: HTTP 403 Forbidden** — historical daily candles are not available on the free tier.

#### Technical indicator endpoint
```
GET /indicator?symbol=NET&resolution=D&from=<unix_ts>&to=<unix_ts>&indicator=sma&timeperiod=50&token=<key>
```
**Result: HTTP 403 Forbidden** — technical indicators also require a paid plan.

#### Basic metrics endpoint
```
GET /stock/metric?symbol=NET&metric=all&token=<key>
```
Returns fundamental data (P/E, EPS, debt ratios, 52-week high/low).  
**Result: Available, but no moving averages or rolling lows** — only `52WeekHigh`, `52WeekLow`, and `5DayPriceReturnDaily` are price-related, which are insufficient for the calculations needed.

### Finnhub free-tier summary

| Endpoint | Free Tier |
|---|---|
| `/quote` — live price, prev close, day high/low | ✅ Works |
| `/stock/profile2` — company name, sector, exchange | ✅ Works |
| `/stock/candle` — daily OHLCV history | ❌ 403 |
| `/indicator` — SMA, RSI, MACD, etc. | ❌ 403 |
| `/stock/metric` — fundamentals | ✅ Works (no MA data) |

**Conclusion:** Finnhub free tier is sufficient for live quotes but cannot provide the historical data required for SMA or rolling low calculations.

---

## API 2 — Yahoo Finance (added for strategy calculations)

**Base URL:** `https://query1.finance.yahoo.com/v8/finance/chart`  
**Auth:** None — fully public endpoint, no API key required

### Endpoint used
```
GET /v8/finance/chart/<TICKER>?interval=1d&range=3mo&includePrePost=false
```

### Response shape (simplified)
```json
{
  "chart": {
    "result": [{
      "timestamp": [1234567890, ...],
      "indicators": {
        "quote": [{
          "open":   [...],
          "high":   [...],
          "low":    [...],
          "close":  [...],
          "volume": [...]
        }]
      }
    }]
  }
}
```

**Result: HTTP 200** — returns ~63 trading days (3 calendar months) of daily candles.

### How the two values are computed

```js
const closes = result.indicators.quote[0].close.filter(v => v != null);
const lows   = result.indicators.quote[0].low.filter(v => v != null);

// 50-day SMA: average of last 50 closing prices
const sma50 = closes.slice(-50).reduce((a, b) => a + b, 0) / Math.min(closes.length, 50);

// 10-day lowest low: minimum of last 10 daily lows
const low10 = Math.min(...lows.slice(-10));
```

### Verified live values for NET (Cloudflare) — 2 June 2026

Fetched and cross-checked against Finnhub quote response (`l` field = day low $242.37, confirming data alignment):

| Metric | Value |
|---|---|
| 50-day SMA | computed from full 50-close dataset |
| 10-day lowest low | ~**$206.73** |
| Current price | **$270.82** (+11.99% on the day) |

The previous close of **$241.82** that the app was displaying before refresh was Finnhub's `pc` (previous close) field — the app had cached it during closed-market hours when `c` (current price) returned 0.

---

## Implementation in the App

The logic lives in `API.strategyData(ticker, force)` inside `android/app/src/main/assets/www/index.html`.

```
Flow when user taps ↻ on Trade Detail:
  1. refreshPTDetail()
     ├─ API.quote(ticker, force=true)     → Finnhub  — live price + change
     ├─ API.rate(force=true)              → Frankfurter/ER-API — USD/EUR rate
     └─ loadStrategyData(ticker, rate, ptId, force=true)
           └─ API.strategyData(ticker)    → Yahoo Finance — 50-day SMA + 10-day low
```

Results are cached per ticker for 10 minutes (keyed as `sd_<TICKER>` in localStorage) to avoid redundant fetches when the user navigates back and forth.

---

## Why Not Use a Single API

| Need | Finnhub Free | Yahoo Finance |
|---|---|---|
| Live quote (price, change%) | ✅ | Not ideal (slight delay) |
| Exchange rate | ❌ | ❌ (use Frankfurter) |
| 50-day SMA | ❌ 403 | ✅ computed from closes |
| 10-day lowest low | ❌ 403 | ✅ computed from lows |
| API key required | Yes | **No** |

Splitting responsibilities keeps the user-facing API key requirement minimal: only Finnhub requires a key (for live quotes), while historical data for the strategy signals comes from Yahoo Finance silently in the background.
