# Product Requirement Document (PRD)
## Stock Buying Assistant App — EuroTrade Calculator

**Version:** 1.0  
**Date:** 2026-05-29  
**Author:** Product Team  
**Status:** Ready for Development

---

## Table of Contents

1. [Product Overview](#1-product-overview)
2. [User Problem](#2-user-problem)
3. [Target Users](#3-target-users)
4. [Goals and Non-Goals](#4-goals-and-non-goals)
5. [User Journeys](#5-user-journeys)
6. [Functional Requirements](#6-functional-requirements)
7. [Calculation Logic](#7-calculation-logic)
8. [UI/UX Requirements](#8-uiux-requirements)
9. [Screen-by-Screen Specification](#9-screen-by-screen-specification)
10. [Data Model](#10-data-model)
11. [API Integration Plan](#11-api-integration-plan)
12. [Edge Cases](#12-edge-cases)
13. [MVP Scope](#13-mvp-scope)
14. [Future Enhancements](#14-future-enhancements)
15. [Acceptance Criteria](#15-acceptance-criteria)
16. [Example Calculation — SMCI](#16-example-calculation--smci)
17. [Suggested Tech Stack](#17-suggested-tech-stack)
18. [Risks and Limitations](#18-risks-and-limitations)
19. [Financial Disclaimer Wording](#19-financial-disclaimer-wording)
20. [Step-by-Step Development Roadmap](#20-step-by-step-development-roadmap)

---

## 1. Product Overview

**App Name:** EuroTrade Calculator (working title)  
**Platform:** Android (MVP), iOS (Phase 2)  
**App Category:** Finance / Personal Utility  
**Target Market:** European retail investors who receive stock recommendations in USD

### Summary

EuroTrade Calculator is a mobile-first Android application that bridges the currency gap between USD-denominated stock recommendations and EUR-based European brokerage accounts. The app fetches live stock prices and exchange rates, performs automatic USD/EUR conversions, and presents gain/loss scenarios in a clear calculation table — empowering users to make faster, more informed trade decisions without manual currency math.

The app is a **calculation and tracking assistant only**. It does not execute trades, manage portfolios, or provide financial advice.

---

## 2. User Problem

### Primary Problem

A European retail investor receives stock trade ideas from an advisor in USD (e.g., "Buy SMCI at $42.00, target $52.00, stop-loss $38.00"). Their European broker displays prices in EUR. The investor must:

1. Manually look up the current EUR/USD exchange rate.
2. Convert every price point (buy, target, stop-loss) to EUR.
3. Calculate percentage gain/loss scenarios.
4. Repeat this every time a new idea arrives or the rate moves.

This is slow, error-prone, and disruptive to the decision-making flow.

### Secondary Problem

When the investor enters a position at a EUR price (e.g., they bought at €38.50), they want to quickly see what the equivalent USD price is and what their gain/loss looks like at various price levels — all in both currencies simultaneously.

### Pain Points

| Pain Point | Impact |
|---|---|
| Manual exchange rate lookup | Time-consuming, rate may be stale |
| Multi-step price conversion | Error-prone mental math |
| No single view of USD + EUR | Context switching between apps |
| No gain/loss scenarios at a glance | Slower trade decisions |
| No saved watchlist | Must re-enter tickers each time |

---

## 3. Target Users

### Primary User: The EUR-Based Investor with USD Advisor

- **Profile:** Individual retail investor, 30–65 years old
- **Broker:** European broker (DEGIRO, Trade Republic, Flatex, Revolut, etc.)
- **Advisor:** Independent stock advisor, newsletter, or social signal source that quotes prices in USD
- **Technical comfort:** Medium — comfortable with financial apps, not a developer
- **Usage pattern:** Opens app when a trade idea arrives; checks watchlist daily

### Secondary User: The Self-Directed Currency-Aware Trader

- **Profile:** Active trader who trades both US-listed and EU-listed stocks
- **Need:** Quick USD↔EUR conversion with gain/loss table, no advisor input needed
- **Usage pattern:** Uses the manual calculator screen frequently

### Anti-User (Out of Scope)

- Professional fund managers with Bloomberg terminals
- Algorithmic traders needing API-level data feeds
- Users seeking trade execution within the app

---

## 4. Goals and Non-Goals

### Goals

| ID | Goal |
|---|---|
| G1 | Fetch live or near-live stock price for any US-listed ticker in USD |
| G2 | Fetch live USD/EUR exchange rate |
| G3 | Convert all prices between USD and EUR instantly |
| G4 | Show gain/loss table for ±5%, ±10% and advisor-defined targets |
| G5 | Allow advisor trade input (buy/target/stop-loss in USD) with EUR conversion |
| G6 | Allow manual EUR or USD price entry with instant conversion |
| G7 | Save a personal watchlist with notes |
| G8 | Notify user when price hits target or stop-loss (optional) |
| G9 | Display company metadata (name, exchange, sector) |
| G10 | Handle API failures and market-closed state gracefully |

### Non-Goals

| ID | Non-Goal | Reason |
|---|---|---|
| NG1 | Execute trades or connect to broker | Out of scope, regulated activity |
| NG2 | Provide financial advice or recommendations | Legal/regulatory risk |
| NG3 | Support currencies other than USD/EUR in MVP | Scope control |
| NG4 | Historical price charts | Phase 2 |
| NG5 | Portfolio P&L tracking | Phase 2 |
| NG6 | Multi-user / cloud sync | Phase 2 |
| NG7 | iOS app | Phase 2 |

---

## 5. User Journeys

### Journey 1: New Trade Idea from Advisor

```
Advisor message received: "Buy SMCI at $42, target $52, stop-loss $38"
  │
  ▼
User opens EuroTrade Calculator
  │
  ▼
Taps search bar → types "SMCI" → taps Search
  │
  ▼
App fetches: stock price, company info, USD/EUR rate
  │
  ▼
Stock Detail Screen shows:
  - Super Micro Computer Inc. | NASDAQ | Technology
  - Current price: $45.20 USD | €41.85 EUR
  - Exchange rate: 1 USD = 0.9259 EUR (timestamp)
  │
  ▼
User taps "Add Advisor Trade"
  │
  ▼
Advisor Trade Input Screen:
  - Buy: $42.00 → €38.88
  - Target: $52.00 → €48.15
  - Stop-loss: $38.00 → €35.18
  - Potential gain: +23.8% | Potential loss: -9.5%
  │
  ▼
User reviews calculation table
  │
  ▼
User taps "Add to Watchlist" + adds note: "Advisor signal 2026-05-29"
  │
  ▼
Stock saved to Watchlist
```

### Journey 2: Manual EUR Price Entry

```
User opens app, navigates to Manual Calculator
  │
  ▼
Selects EUR input mode
  │
  ▼
Types: €38.50 (their actual buy price in EUR)
  │
  ▼
App instantly shows:
  - USD equivalent: $41.58
  - +5%: €40.43 / $43.66
  - +10%: €42.35 / $45.74
  - -5%: €36.58 / $39.50
  - -10%: €34.65 / $37.43
```

### Journey 3: Daily Watchlist Check

```
User opens app → taps Watchlist tab
  │
  ▼
Sees list of saved stocks with:
  - Current USD price
  - Current EUR price
  - % change today
  - Target status (Above/Below/At target)
  │
  ▼
Taps SMCI → views updated Stock Detail Screen
  │
  ▼
Updates advisor notes if needed
```

---

## 6. Functional Requirements

### FR-01: Ticker Search

| ID | Requirement | Priority |
|---|---|---|
| FR-01.1 | User can enter a ticker symbol (e.g., SMCI, NVDA, TSLA) | Must Have |
| FR-01.2 | App validates ticker and shows error for invalid symbols | Must Have |
| FR-01.3 | App fetches and displays company name, exchange, sector, currency | Must Have |
| FR-01.4 | Recently searched tickers are shown on home screen (last 10) | Should Have |
| FR-01.5 | Search is case-insensitive | Must Have |

### FR-02: Live Price Fetch

| ID | Requirement | Priority |
|---|---|---|
| FR-02.1 | App fetches latest available stock price in USD | Must Have |
| FR-02.2 | App shows timestamp of last price update | Must Have |
| FR-02.3 | App shows market status (Open / Closed / Pre-market) | Should Have |
| FR-02.4 | App shows day's change (USD and %) | Should Have |
| FR-02.5 | Manual refresh button available | Must Have |
| FR-02.6 | Optional: auto-refresh every 60 seconds when screen is active | Nice to Have |

### FR-03: Exchange Rate

| ID | Requirement | Priority |
|---|---|---|
| FR-03.1 | App fetches latest USD/EUR exchange rate | Must Have |
| FR-03.2 | Rate timestamp is displayed | Must Have |
| FR-03.3 | Rate is cached locally if API unavailable | Must Have |
| FR-03.4 | User can see the rate used for calculations | Must Have |

### FR-04: USD/EUR Conversion

| ID | Requirement | Priority |
|---|---|---|
| FR-04.1 | All USD prices are converted to EUR using current rate | Must Have |
| FR-04.2 | Manual EUR input converts to USD | Must Have |
| FR-04.3 | All calculation table rows show both USD and EUR | Must Have |

### FR-05: Gain/Loss Calculation Table

| ID | Requirement | Priority |
|---|---|---|
| FR-05.1 | Table shows: current price, +5%, +10%, -5%, -10% | Must Have |
| FR-05.2 | Each row shows USD and EUR values | Must Have |
| FR-05.3 | Gain rows shown in green, loss rows in red, current in neutral | Must Have |
| FR-05.4 | If advisor target is set, add "Advisor Target" row | Must Have |
| FR-05.5 | If stop-loss is set, add "Stop-Loss" row | Must Have |

### FR-06: Manual Calculator

| ID | Requirement | Priority |
|---|---|---|
| FR-06.1 | User can input a price in EUR and see USD equivalent | Must Have |
| FR-06.2 | User can input a price in USD and see EUR equivalent | Must Have |
| FR-06.3 | Switching currency mode recalculates all values instantly | Must Have |
| FR-06.4 | Calculator is accessible without a ticker search | Must Have |

### FR-07: Advisor Trade Input

| ID | Requirement | Priority |
|---|---|---|
| FR-07.1 | User can enter buy price in USD | Must Have |
| FR-07.2 | User can enter target sell price in USD | Must Have |
| FR-07.3 | User can enter stop-loss price in USD | Must Have |
| FR-07.4 | All three values are converted to EUR and displayed | Must Have |
| FR-07.5 | Potential profit % is calculated and displayed | Must Have |
| FR-07.6 | Potential loss % is calculated and displayed | Must Have |
| FR-07.7 | Risk/reward ratio is displayed | Should Have |

### FR-08: Watchlist

| ID | Requirement | Priority |
|---|---|---|
| FR-08.1 | User can save a stock to their watchlist | Must Have |
| FR-08.2 | Watchlist persists across app sessions (local storage) | Must Have |
| FR-08.3 | Watchlist shows current USD/EUR price and day % change | Must Have |
| FR-08.4 | User can remove a stock from watchlist | Must Have |
| FR-08.5 | User can add/edit personal notes for each watchlist entry | Must Have |
| FR-08.6 | Watchlist shows target status (At/Above/Below target) | Should Have |

### FR-09: Price Alerts

| ID | Requirement | Priority |
|---|---|---|
| FR-09.1 | User can set a target price alert for a watchlist stock | Should Have |
| FR-09.2 | User can set a stop-loss alert for a watchlist stock | Should Have |
| FR-09.3 | App sends local notification when price crosses threshold | Should Have |
| FR-09.4 | Alerts work only when app is open or in background (MVP) | Should Have |
| FR-09.5 | User can enable/disable individual alerts | Should Have |

### FR-10: Error Handling

| ID | Requirement | Priority |
|---|---|---|
| FR-10.1 | Show clear error for invalid ticker symbols | Must Have |
| FR-10.2 | Show last cached price with staleness warning if API fails | Must Have |
| FR-10.3 | Show "Market Closed" indicator and last close price | Must Have |
| FR-10.4 | Show network error with retry option | Must Have |
| FR-10.5 | Never crash the app on API failure | Must Have |

---

## 7. Calculation Logic

### 7.1 Currency Conversion

```
// USD to EUR
eur_price = usd_price / usd_to_eur_rate
// Example: $45.20 / 1.0804 = €41.84

// EUR to USD (if user enters EUR)
usd_price = eur_price * usd_to_eur_rate
// Example: €38.50 * 1.0804 = $41.59
```

> Note: API rate format varies. If the API returns EUR/USD (e.g., 0.9259), then:
> `eur_price = usd_price * eur_usd_rate`
> Always confirm the rate direction from the API response and document accordingly.

### 7.2 Gain/Loss Scenarios

```
gain_5pct  = base_price * 1.05
gain_10pct = base_price * 1.10
loss_5pct  = base_price * 0.95
loss_10pct = base_price * 0.90
```

Apply same calculation in both USD and EUR (or convert after calculation — both give same result if rate is constant).

### 7.3 Advisor Profit Calculation

```
profit_pct = ((target_price - buy_price) / buy_price) * 100
loss_pct   = ((buy_price - stop_loss_price) / buy_price) * 100
risk_reward_ratio = profit_pct / loss_pct
```

**Example:**
- Buy: $42.00, Target: $52.00, Stop-loss: $38.00
- Profit % = ((52 - 42) / 42) × 100 = **+23.81%**
- Loss % = ((42 - 38) / 42) × 100 = **-9.52%**
- Risk/Reward = 23.81 / 9.52 = **2.5:1**

### 7.4 EUR Equivalent of Advisor Values

```
buy_eur        = buy_usd / usd_to_eur_rate
target_eur     = target_usd / usd_to_eur_rate
stop_loss_eur  = stop_loss_usd / usd_to_eur_rate
```

### 7.5 Rounding Rules

- Display 2 decimal places for all prices.
- Display 2 decimal places for percentages.
- Display 4 decimal places for exchange rates.
- Intermediate calculations use full floating-point precision; round only at display time.

---

## 8. UI/UX Requirements

### 8.1 Design Principles

| Principle | Detail |
|---|---|
| Mobile-first | Designed for one-thumb use on a 6-inch screen |
| Clarity over density | Large text for prices, clear labels |
| Speed | Key action (ticker search to result) under 3 seconds |
| Non-expert friendly | No financial jargon without explanation |
| Dark mode support | Full dark/light mode toggle |

### 8.2 Color System

| Element | Light Mode | Dark Mode |
|---|---|---|
| Background | #FFFFFF | #121212 |
| Surface / Card | #F5F5F5 | #1E1E1E |
| Gain / Green | #2E7D32 | #66BB6A |
| Loss / Red | #C62828 | #EF5350 |
| Neutral / Primary | #1565C0 | #42A5F5 |
| Text Primary | #212121 | #EEEEEE |
| Text Secondary | #757575 | #9E9E9E |

### 8.3 Typography

- Price values: Bold, 24sp minimum
- Labels: Regular, 14sp
- Secondary info (timestamps, exchange): 12sp, secondary color

### 8.4 Navigation

- Bottom navigation bar with 4 tabs: Home, Calculator, Watchlist, Settings
- No hamburger menus — all primary actions accessible within 2 taps

### 8.5 Accessibility

- Minimum touch target: 48×48dp
- Color is never the only indicator (always pair with text/icon)
- Support system font size scaling

---

## 9. Screen-by-Screen Specification

---

### Screen 1: Home Screen

**Purpose:** Entry point; search for stocks and see recently viewed and watchlist summary.

**Layout:**
```
┌─────────────────────────────────┐
│  EuroTrade Calculator    [⚙️]  │
├─────────────────────────────────┤
│  🔍 Search ticker (e.g. SMCI)  │
├─────────────────────────────────┤
│  RECENTLY VIEWED                │
│  ┌──────┬───────┬──────────┐   │
│  │SMCI  │$45.20 │€41.84    │   │
│  │NVDA  │$890.15│€824.16   │   │
│  └──────┴───────┴──────────┘   │
├─────────────────────────────────┤
│  WATCHLIST PREVIEW              │
│  ┌──────┬───────┬──────┬─────┐ │
│  │TSLA  │$245.00│€226.9│+1.2%│ │
│  │AAPL  │$198.50│€183.8│-0.4%│ │
│  └──────┴───────┴──────┴─────┘ │
├─────────────────────────────────┤
│  [Home] [Calc] [Watch] [Sett]  │
└─────────────────────────────────┘
```

**Interactions:**
- Tapping search bar opens keyboard and enables typing
- Tapping a recent/watchlist item navigates to Stock Detail Screen
- Tapping "See All" on watchlist navigates to Watchlist Screen

**States:**
- Empty state (first launch): show onboarding tip "Search for a ticker to get started"
- Loading state: skeleton placeholders for list items

---

### Screen 2: Stock Detail Screen

**Purpose:** Show all data for a specific stock — prices, conversion, and gain/loss table.

**Layout:**
```
┌─────────────────────────────────┐
│  ← SMCI             [★ Watch]  │
├─────────────────────────────────┤
│  Super Micro Computer Inc.      │
│  NASDAQ · Technology · USD      │
├─────────────────────────────────┤
│  CURRENT PRICE                  │
│  $45.20 USD        €41.84 EUR   │
│  ▲ +$0.85 (+1.92%) today        │
│  Rate: 1 USD = 0.9259 EUR       │
│  Updated: 14:32 EST · Market Open│
├─────────────────────────────────┤
│  CALCULATION TABLE              │
│  ┌──────────────┬───────┬──────┐│
│  │ Level        │  USD  │  EUR ││
│  ├──────────────┼───────┼──────┤│
│  │ -10% Loss    │$40.68 │€37.66││  ← Red
│  │ -5% Loss     │$42.94 │€39.75││  ← Red
│  │ ■ Current    │$45.20 │€41.84││  ← Blue/Neutral
│  │ +5% Gain     │$47.46 │€43.93││  ← Green
│  │ +10% Gain    │$49.72 │€46.02││  ← Green
│  └──────────────┴───────┴──────┘│
├─────────────────────────────────┤
│  [+ Add Advisor Trade]          │
│  [⟳ Refresh]    [🗒 Add Note]   │
└─────────────────────────────────┘
```

**With Advisor Trade Added:**
```
  ADVISOR TRADE                    
  ┌──────────────┬───────┬──────┐  
  │ Stop-Loss    │$38.00 │€35.18│  ← Red
  │ Buy Target   │$42.00 │€38.88│  ← Amber
  │ ■ Current    │$45.20 │€41.84│  ← Blue
  │ Advisor Sell │$52.00 │€48.15│  ← Green
  └──────────────┴───────┴──────┘  
  Potential Gain: +23.81%          
  Potential Loss: -9.52%           
  Risk/Reward: 2.5:1               
```

**Interactions:**
- Star icon toggles watchlist
- Refresh button triggers new API calls
- "Add Advisor Trade" navigates to Advisor Trade Input Screen
- "Add Note" opens a text input dialog

---

### Screen 3: Manual Calculator Screen

**Purpose:** Freestanding currency/gain calculator with no ticker required.

**Layout:**
```
┌─────────────────────────────────┐
│  Manual Calculator              │
├─────────────────────────────────┤
│  Exchange Rate                  │
│  1 USD = 0.9259 EUR    [↻ Rate] │
├─────────────────────────────────┤
│  Enter Base Price               │
│  ┌──────┐  ┌────────────────┐   │
│  │[USD] │  │    45.20       │   │
│  └──────┘  └────────────────┘   │
│  [Switch to EUR input]          │
├─────────────────────────────────┤
│  RESULTS                        │
│  Converted: €41.84 EUR          │
│                                 │
│  ┌──────────────┬───────┬──────┐│
│  │ -10%         │$40.68 │€37.66││
│  │ -5%          │$42.94 │€39.75││
│  │ ■ Base       │$45.20 │€41.84││
│  │ +5%          │$47.46 │€43.93││
│  │ +10%         │$49.72 │€46.02││
│  └──────────────┴───────┴──────┘│
└─────────────────────────────────┘
```

**Interactions:**
- Typing in the input updates table in real time (no button press needed)
- Switch button swaps input currency; recalculates all
- Rate refresh button fetches latest exchange rate

---

### Screen 4: Advisor Trade Input Screen

**Purpose:** Enter all three advisor price points in USD; see EUR equivalents and P&L summary.

**Layout:**
```
┌─────────────────────────────────┐
│  ← Advisor Trade — SMCI        │
├─────────────────────────────────┤
│  Rate: 1 USD = 0.9259 EUR       │
├─────────────────────────────────┤
│  Buy Price (USD)                │
│  ┌─────────────────────────┐    │
│  │  42.00                  │    │
│  └─────────────────────────┘    │
│  = €38.88 EUR                   │
├─────────────────────────────────┤
│  Target Sell Price (USD)        │
│  ┌─────────────────────────┐    │
│  │  52.00                  │    │
│  └─────────────────────────┘    │
│  = €48.15 EUR                   │
├─────────────────────────────────┤
│  Stop-Loss Price (USD)          │
│  ┌─────────────────────────┐    │
│  │  38.00                  │    │
│  └─────────────────────────┘    │
│  = €35.18 EUR                   │
├─────────────────────────────────┤
│  SUMMARY                        │
│  Potential Gain:  +23.81% 🟢    │
│  Potential Loss:   -9.52% 🔴    │
│  Risk/Reward Ratio:   2.5:1     │
├─────────────────────────────────┤
│  [Save to Watchlist]            │
└─────────────────────────────────┘
```

**Interactions:**
- Each field converts to EUR instantly as user types
- All three fields are optional — any subset can be filled
- Profit/loss summary only shows when both buy and at least one of target/stop-loss are filled

---

### Screen 5: Watchlist Screen

**Purpose:** Overview of all saved stocks with live prices and target status.

**Layout:**
```
┌─────────────────────────────────┐
│  My Watchlist              [+]  │
├─────────────────────────────────┤
│  ┌───────────────────────────┐  │
│  │ SMCI                      │  │
│  │ Super Micro Computer Inc. │  │
│  │ $45.20 / €41.84  +1.92%🟢│  │
│  │ Target: $52 · SL: $38     │  │
│  │ Status: ● Below Target    │  │
│  │ Note: "Advisor signal..."  │  │
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │ NVDA                      │  │
│  │ NVIDIA Corporation        │  │
│  │$890.15 / €824.16  -0.54%🔴│  │
│  │ No advisor targets set    │  │
│  └───────────────────────────┘  │
├─────────────────────────────────┤
│  Last updated: 14:35  [↻ All]   │
└─────────────────────────────────┘
```

**Target Status Labels:**
- "At Target" — current price ≥ advisor target price
- "Below Target" — current price between buy and target
- "Stop-Loss Reached" — current price ≤ stop-loss
- "No Targets Set" — advisor values not entered

**Interactions:**
- Tap item → Stock Detail Screen
- Swipe left → Delete from watchlist (with confirmation)
- Long press → Edit note
- Refresh All button fetches all watchlist prices in parallel

---

### Screen 6: Settings Screen

**Purpose:** App configuration and preferences.

**Sections:**
```
┌─────────────────────────────────┐
│  Settings                       │
├─────────────────────────────────┤
│  DISPLAY                        │
│  Dark Mode            [Toggle]  │
│  Currency Primary     [EUR/USD] │
├─────────────────────────────────┤
│  DATA                           │
│  Auto-Refresh         [Toggle]  │
│  Refresh Interval     [60s ▾]   │
│  Clear Cache          [Button]  │
├─────────────────────────────────┤
│  ALERTS                         │
│  Enable Notifications [Toggle]  │
├─────────────────────────────────┤
│  ABOUT                          │
│  Version 1.0.0                  │
│  Financial Disclaimer   [View]  │
│  Privacy Policy         [View]  │
└─────────────────────────────────┘
```

---

## 10. Data Model

### 10.1 Local Database Schema (Room / SQLite)

#### Table: `watchlist`

| Column | Type | Description |
|---|---|---|
| `id` | INTEGER PRIMARY KEY | Auto-increment |
| `ticker` | TEXT NOT NULL | e.g., "SMCI" |
| `company_name` | TEXT | e.g., "Super Micro Computer Inc." |
| `exchange` | TEXT | e.g., "NASDAQ" |
| `sector` | TEXT | e.g., "Technology" |
| `currency` | TEXT | e.g., "USD" |
| `added_at` | INTEGER | Unix timestamp |
| `notes` | TEXT | User's personal notes |
| `advisor_buy_usd` | REAL | Advisor buy price in USD |
| `advisor_target_usd` | REAL | Advisor target price in USD |
| `advisor_stoploss_usd` | REAL | Advisor stop-loss price in USD |
| `alert_target_enabled` | INTEGER | 0/1 boolean |
| `alert_stoploss_enabled` | INTEGER | 0/1 boolean |

#### Table: `price_cache`

| Column | Type | Description |
|---|---|---|
| `ticker` | TEXT PRIMARY KEY | Stock ticker |
| `price_usd` | REAL | Last fetched price in USD |
| `change_usd` | REAL | Day change amount |
| `change_pct` | REAL | Day change percentage |
| `market_status` | TEXT | "OPEN", "CLOSED", "PRE_MARKET" |
| `fetched_at` | INTEGER | Unix timestamp |

#### Table: `exchange_rate_cache`

| Column | Type | Description |
|---|---|---|
| `id` | INTEGER PRIMARY KEY | Always 1 (single row) |
| `usd_to_eur` | REAL | e.g., 0.9259 |
| `fetched_at` | INTEGER | Unix timestamp |

#### Table: `recent_searches`

| Column | Type | Description |
|---|---|---|
| `id` | INTEGER PRIMARY KEY | Auto-increment |
| `ticker` | TEXT | Ticker symbol |
| `searched_at` | INTEGER | Unix timestamp |

### 10.2 In-Memory Data Models (Kotlin Data Classes)

```kotlin
data class StockInfo(
    val ticker: String,
    val companyName: String,
    val exchange: String,
    val sector: String,
    val currency: String,
    val priceUsd: Double,
    val changeUsd: Double,
    val changePct: Double,
    val marketStatus: MarketStatus,
    val fetchedAt: Long
)

enum class MarketStatus { OPEN, CLOSED, PRE_MARKET, UNKNOWN }

data class ExchangeRate(
    val usdToEur: Double,
    val fetchedAt: Long
)

data class CalculationRow(
    val label: String,
    val priceUsd: Double,
    val priceEur: Double,
    val type: RowType  // GAIN, LOSS, NEUTRAL, ADVISOR_TARGET, STOP_LOSS
)

enum class RowType { GAIN, LOSS, NEUTRAL, ADVISOR_TARGET, STOP_LOSS, ADVISOR_BUY }

data class AdvisorTrade(
    val ticker: String,
    val buyUsd: Double?,
    val targetUsd: Double?,
    val stopLossUsd: Double?,
    val profitPct: Double?,
    val lossPct: Double?,
    val riskReward: Double?
)

data class WatchlistItem(
    val stockInfo: StockInfo,
    val advisorTrade: AdvisorTrade?,
    val notes: String,
    val targetStatus: TargetStatus,
    val alertTargetEnabled: Boolean,
    val alertStopLossEnabled: Boolean
)

enum class TargetStatus { AT_TARGET, BELOW_TARGET, STOP_LOSS_REACHED, NO_TARGETS }
```

---

## 11. API Integration Plan

### 11.1 Stock Price API

**Recommended options (choose one):**

| API | Free Tier | Delay | Notes |
|---|---|---|---|
| **Alpha Vantage** | 25 calls/day | 15 min | Easy to use, good docs |
| **Yahoo Finance (unofficial)** | Unlimited | ~1 min | Unofficial, may break |
| **Finnhub** | 60 calls/min | Real-time (US market hours) | Best free option |
| **Twelve Data** | 800 calls/day | Real-time | Good REST API |

**Recommended for MVP: Finnhub** (free, real-time, well-documented)

#### Finnhub Endpoints Used

```
GET https://finnhub.io/api/v1/quote?symbol=SMCI&token={API_KEY}
Response:
{
  "c": 45.20,   // current price
  "d": 0.85,    // change
  "dp": 1.92,   // percent change
  "h": 46.10,   // high
  "l": 44.50,   // low
  "o": 44.35,   // open
  "pc": 44.35,  // previous close
  "t": 1716980400  // timestamp
}

GET https://finnhub.io/api/v1/stock/profile2?symbol=SMCI&token={API_KEY}
Response:
{
  "name": "Super Micro Computer Inc.",
  "ticker": "SMCI",
  "exchange": "NASDAQ NMS",
  "finnhubIndustry": "Technology",
  "currency": "USD"
}
```

### 11.2 Exchange Rate API

**Recommended options:**

| API | Free Tier | Notes |
|---|---|---|
| **Open Exchange Rates** | 1000 calls/mo | Reliable, good free tier |
| **ExchangeRate-API** | 1500 calls/mo | Very simple |
| **Frankfurter API** | Unlimited | Open source, ECB data, no key needed |

**Recommended for MVP: Frankfurter API** (free, no API key required, uses ECB rates)

```
GET https://api.frankfurter.app/latest?from=USD&to=EUR
Response:
{
  "amount": 1.0,
  "base": "USD",
  "date": "2026-05-29",
  "rates": { "EUR": 0.9259 }
}
```

### 11.3 API Security

- **Never embed API keys in the Android APK** — keys can be extracted by decompiling.
- **MVP approach:** Use a lightweight backend proxy (Firebase Cloud Functions or a simple Node.js endpoint on Railway/Render) that holds the API key and forwards requests.
- **Alternative MVP approach:** Use APIs that are safe for client-side use (Frankfurter needs no key; Finnhub free-tier key has limited value, acceptable risk for personal use).
- All network calls over HTTPS only.
- Add `android:usesCleartextTraffic="false"` in the manifest.

### 11.4 Backend Proxy Architecture (Recommended)

```
Android App
    │
    │ HTTPS (no API keys)
    ▼
Firebase Cloud Function (proxy)
    │
    ├── → Finnhub API (stock prices)
    └── → Frankfurter API (exchange rates)
```

This keeps API keys server-side and allows rate limiting per user.

### 11.5 Caching Strategy

| Data | Cache Duration | Fallback |
|---|---|---|
| Stock price | 60 seconds | Show cached + staleness warning |
| Exchange rate | 10 minutes | Show cached + staleness warning |
| Company profile | 24 hours | Show cached (rarely changes) |
| Recent searches | Permanent | Local DB |
| Watchlist | Permanent | Local DB |

---

## 12. Edge Cases

| Edge Case | Expected Behavior |
|---|---|
| Invalid ticker (e.g., "XYZABC") | Show error: "Ticker not found. Please check the symbol." |
| Network unavailable | Show cached data with red "Offline — using cached data" banner |
| API rate limit hit | Show cached data with warning; disable auto-refresh |
| Market closed (weekend/holiday) | Show "Market Closed" badge; show last close price |
| Pre-market / after-hours | Show "Pre-Market" or "After Hours" badge; show extended price if available, else last close |
| Exchange rate unavailable | Use cached rate; show "Rate may be outdated" |
| Stock not listed in USD | Show price in original currency; disable USD/EUR conversion with message |
| Advisor buy > current price | Show all values; no error (user may be planning a buy) |
| Stop-loss > buy price | Show validation warning: "Stop-loss should be below buy price" |
| Target < buy price | Show validation warning: "Target should be above buy price" |
| User enters 0 or negative price | Show validation: "Please enter a positive price" |
| Watchlist > 50 stocks | Show warning: "Consider removing stocks you no longer track" |
| App in background during alert check | Use WorkManager for periodic background checks |
| Device timezone ≠ market timezone | Always display market time as EST/EDT with explicit label |

---

## 13. MVP Scope

### In MVP (Version 1.0)

| Feature | Status |
|---|---|
| Ticker search | ✅ |
| Stock price fetch (Finnhub, 15-min delay acceptable) | ✅ |
| Company info display | ✅ |
| USD/EUR exchange rate fetch (Frankfurter) | ✅ |
| USD→EUR conversion | ✅ |
| Gain/loss table (±5%, ±10%) | ✅ |
| Manual calculator (EUR↔USD input) | ✅ |
| Advisor trade input screen | ✅ |
| Profit/loss summary with risk/reward | ✅ |
| Watchlist (save/remove/notes) | ✅ |
| Recently viewed stocks | ✅ |
| Dark mode | ✅ |
| Error handling + cached fallback | ✅ |
| Financial disclaimer screen | ✅ |
| Manual refresh | ✅ |

### Deferred to Phase 2

| Feature | Status |
|---|---|
| Price alerts / push notifications | Phase 2 |
| Auto-refresh in background | Phase 2 |
| Historical price charts | Phase 2 |
| Portfolio P&L tracking | Phase 2 |
| Cloud sync / multi-device | Phase 2 |
| iOS app | Phase 2 |
| Additional currency pairs | Phase 2 |
| Stock screener / discovery | Phase 2 |

---

## 14. Future Enhancements

| ID | Enhancement | Description |
|---|---|---|
| FE-01 | Price alerts | Push notification when stock hits target or stop-loss |
| FE-02 | Historical charts | Simple 1W/1M/3M/1Y price chart per stock |
| FE-03 | Portfolio tracker | Track position size, average buy price, total P&L |
| FE-04 | Multi-currency | Support GBP, CHF, SEK in addition to EUR |
| FE-05 | iOS app | SwiftUI implementation sharing same backend proxy |
| FE-06 | Cloud sync | Optional account + watchlist sync across devices |
| FE-07 | Advisor history | Log all advisor signals with outcome tracking |
| FE-08 | Widget | Home screen widget showing watchlist prices |
| FE-09 | CSV export | Export watchlist and calculation history |
| FE-10 | Broker fee calculator | Factor in brokerage fee in profit calculation |

---

## 15. Acceptance Criteria

### AC-01: Ticker Search

- [ ] Searching "SMCI" returns "Super Micro Computer Inc." with price and exchange info within 5 seconds
- [ ] Searching "XYZINVALID" shows an error message
- [ ] Search is case-insensitive (smci = SMCI)

### AC-02: Price & Rate Display

- [ ] Current price shown in both USD and EUR on Stock Detail Screen
- [ ] Exchange rate and its timestamp are visible
- [ ] Market status (Open/Closed) is visible

### AC-03: Gain/Loss Table

- [ ] Table shows 5 rows: -10%, -5%, Current, +5%, +10%
- [ ] Each row shows USD and EUR values
- [ ] Gain rows are green, loss rows are red, current row is neutral
- [ ] Values are mathematically correct (see Section 7.2)

### AC-04: Manual Calculator

- [ ] Entering €38.50 instantly shows $41.58 USD (at rate 1.0800)
- [ ] Switching to USD input mode recalculates correctly
- [ ] Calculation table updates in real time as user types

### AC-05: Advisor Trade

- [ ] Entering buy=$42, target=$52, stop-loss=$38 shows EUR equivalents
- [ ] Profit% shown as +23.81%, Loss% as -9.52%, R/R as 2.5:1
- [ ] Warning shown if stop-loss > buy price

### AC-06: Watchlist

- [ ] Stock can be added to and removed from watchlist
- [ ] Watchlist persists after app restart
- [ ] Notes can be added and edited
- [ ] Prices refresh on watchlist when refresh button tapped

### AC-07: Error Handling

- [ ] No crash when API is unreachable
- [ ] Cached data shown with staleness indicator
- [ ] "Market Closed" shown on weekends

### AC-08: Dark Mode

- [ ] All screens render correctly in both light and dark mode
- [ ] Colors follow the spec in Section 8.2

---

## 16. Example Calculation — SMCI

**Input Data:**
- Ticker: SMCI
- Current stock price: $45.20 USD
- USD/EUR rate: 1 USD = 0.9259 EUR (i.e., 1 EUR = 1.0800 USD)
- Advisor buy: $42.00
- Advisor target: $52.00
- Advisor stop-loss: $38.00

**Step 1: Convert current price to EUR**
```
€ = $45.20 × 0.9259 = €41.85
```

**Step 2: Gain/Loss Table**

| Level | USD | EUR |
|---|---|---|
| -10% | $45.20 × 0.90 = **$40.68** | $40.68 × 0.9259 = **€37.67** |
| -5% | $45.20 × 0.95 = **$42.94** | $42.94 × 0.9259 = **€39.77** |
| Current | **$45.20** | **€41.85** |
| +5% | $45.20 × 1.05 = **$47.46** | $47.46 × 0.9259 = **€43.94** |
| +10% | $45.20 × 1.10 = **$49.72** | $49.72 × 0.9259 = **€46.03** |

**Step 3: Advisor Conversion**

| Level | USD | EUR |
|---|---|---|
| Stop-Loss | $38.00 | $38.00 × 0.9259 = **€35.18** |
| Buy | $42.00 | $42.00 × 0.9259 = **€38.89** |
| Current | $45.20 | **€41.85** |
| Target | $52.00 | $52.00 × 0.9259 = **€48.15** |

**Step 4: P&L Summary**
```
Profit % = ((52.00 - 42.00) / 42.00) × 100 = +23.81%
Loss %   = ((42.00 - 38.00) / 42.00) × 100 = -9.52%
R/R Ratio = 23.81 / 9.52 = 2.50 : 1
```

---

## 17. Suggested Tech Stack

### Android App

| Layer | Technology | Reason |
|---|---|---|
| Language | **Kotlin** | Modern, official Android language |
| UI Framework | **Jetpack Compose** | Declarative UI, less boilerplate |
| Architecture | **MVVM + Clean Architecture** | Testable, separation of concerns |
| DI | **Hilt** | Official Android DI, easy setup |
| Networking | **Retrofit + OkHttp** | Industry standard, type-safe |
| JSON | **Gson or Moshi** | Simple JSON parsing |
| Local DB | **Room** | Official SQLite ORM for Android |
| Async | **Kotlin Coroutines + Flow** | Reactive, lightweight |
| Navigation | **Jetpack Navigation** | Official, back-stack management |
| State | **ViewModel + StateFlow** | Lifecycle-aware state |
| Background | **WorkManager** | For future alert polling |
| Notifications | **NotificationCompat** | Local price alerts |

### Backend Proxy (Optional but Recommended)

| Layer | Technology | Reason |
|---|---|---|
| Runtime | **Firebase Cloud Functions** | Free tier, zero ops, instant deploy |
| Language | **Node.js / TypeScript** | Fast to write, good library support |
| Caching | **Firebase Realtime DB or in-memory** | Rate-limit protection |

### Project Structure

```
app/
├── data/
│   ├── api/          # Retrofit interfaces, DTOs
│   ├── db/           # Room DAOs, entities
│   └── repository/   # StockRepository, RateRepository
├── domain/
│   ├── model/        # Domain data classes
│   ├── usecase/      # CalculateGainLossUseCase, etc.
│   └── repository/   # Interfaces
├── presentation/
│   ├── home/         # HomeScreen, HomeViewModel
│   ├── detail/       # StockDetailScreen, DetailViewModel
│   ├── calculator/   # ManualCalcScreen, CalcViewModel
│   ├── advisor/      # AdvisorTradeScreen, AdvisorViewModel
│   ├── watchlist/    # WatchlistScreen, WatchlistViewModel
│   └── settings/     # SettingsScreen
└── di/               # Hilt modules
```

---

## 18. Risks and Limitations

| Risk | Severity | Mitigation |
|---|---|---|
| Finnhub free tier has 60 calls/minute limit | Medium | Cache aggressively; show cached data with warning |
| Yahoo Finance unofficial API can break without notice | High | Avoid; use Finnhub or Twelve Data |
| Stock prices are 15-minute delayed on free tier | Medium | Clearly label delay on screen |
| Exchange rate lags real-time forex | Low | ECB rate (Frankfurter) updates daily; acceptable for retail use |
| API key exposure in APK if not using proxy | High | Always use backend proxy for production |
| App Store rejection if disguised as financial advisor | Medium | Strong disclaimer; clear "calculator only" framing |
| Room database migration needed if schema changes | Low | Plan schema carefully; use Room migrations |
| Non-USD listed stocks (e.g., European stocks) | Medium | Show original currency; skip EUR conversion with message |
| Exchange rate during weekends (markets closed) | Low | Use last available rate; show date of rate |

---

## 19. Financial Disclaimer Wording

The following disclaimer must appear:
1. On first app launch (full-screen, requires "I Understand" tap)
2. In the Settings screen as a tappable "Financial Disclaimer"
3. As a small persistent note on the Stock Detail and Advisor screens

### Full Disclaimer Text

> **Important Disclaimer**
>
> EuroTrade Calculator is a personal calculation and currency conversion tool designed to assist individual investors in converting stock prices between USD and EUR. It is **not** a financial advisory service, and nothing presented in this app constitutes investment advice, a recommendation to buy or sell any security, or a guarantee of investment outcomes.
>
> **Stock prices displayed may be delayed by up to 15 minutes** and may not reflect real-time market conditions. Exchange rates are indicative and may differ from rates offered by your broker.
>
> All calculations are for informational purposes only. Past price performance does not guarantee future results. Investing in stocks involves risk, including the possible loss of principal.
>
> Always consult a qualified financial advisor before making investment decisions. The developer of this app is not liable for any financial losses arising from the use of this application.

### Short Inline Disclaimer (shown on calculation screens)

> *For calculation purposes only. Not financial advice. Prices may be delayed.*

---

## 20. Step-by-Step Development Roadmap

### Phase 0: Setup (Days 1–2)

- [ ] Create Android project in Android Studio (Kotlin, Jetpack Compose)
- [ ] Set up project structure (MVVM + Clean Architecture folders)
- [ ] Add dependencies: Retrofit, Room, Hilt, Coroutines, Navigation
- [ ] Configure `build.gradle` with correct compileSdk (34+) and minSdk (26)
- [ ] Create basic theme with light/dark mode colors from spec
- [ ] Set up version control (Git)
- [ ] Register for Finnhub free API key
- [ ] Test Finnhub and Frankfurter API calls with Postman/curl

### Phase 1: Core Data Layer (Days 3–5)

- [ ] Define Room entities: `WatchlistEntity`, `PriceCacheEntity`, `ExchangeRateCacheEntity`, `RecentSearchEntity`
- [ ] Create Room DAOs for each entity
- [ ] Create Retrofit interfaces for Finnhub (quote, profile2) and Frankfurter (latest rate)
- [ ] Create DTOs (data transfer objects) for API responses
- [ ] Create repositories: `StockRepository`, `ExchangeRateRepository`
- [ ] Implement caching logic in repositories (return cache if fresh, fetch if stale)
- [ ] Write unit tests for repositories

### Phase 2: Domain / Business Logic (Days 6–7)

- [ ] Create use cases:
  - `SearchStockUseCase`
  - `GetExchangeRateUseCase`
  - `CalculateGainLossUseCase`
  - `CalculateAdvisorTradeUseCase`
  - `ConvertCurrencyUseCase`
- [ ] Implement all calculation formulas from Section 7
- [ ] Write unit tests for all calculation use cases with the SMCI example values

### Phase 3: Home Screen (Days 8–9)

- [ ] Build `HomeScreen` composable with search bar, recent searches, watchlist preview
- [ ] Build `HomeViewModel` with search logic and state management
- [ ] Implement recent searches (save to Room on each search)
- [ ] Handle empty states and loading states
- [ ] Wire up navigation to Stock Detail Screen

### Phase 4: Stock Detail Screen (Days 10–12)

- [ ] Build `StockDetailScreen` composable
- [ ] Display company info, current price (USD + EUR), exchange rate + timestamp
- [ ] Build `CalculationTableComponent` (reusable composable for gain/loss table)
- [ ] Color-code rows: green/red/neutral
- [ ] Add watchlist toggle button (star icon)
- [ ] Add refresh button
- [ ] Add "Add Note" dialog
- [ ] Wire up "Add Advisor Trade" navigation

### Phase 5: Manual Calculator Screen (Days 13–14)

- [ ] Build `ManualCalculatorScreen` composable
- [ ] Implement real-time calculation on text input change
- [ ] Implement currency mode switch (EUR ↔ USD input)
- [ ] Show conversion result + gain/loss table
- [ ] Fetch and display current exchange rate with refresh

### Phase 6: Advisor Trade Screen (Days 15–16)

- [ ] Build `AdvisorTradeScreen` composable
- [ ] Three input fields (buy, target, stop-loss in USD)
- [ ] Real-time EUR conversion per field
- [ ] P&L summary section (profit %, loss %, R/R ratio)
- [ ] Input validation (stop-loss < buy price, target > buy price)
- [ ] Save to watchlist with all advisor data

### Phase 7: Watchlist Screen (Days 17–18)

- [ ] Build `WatchlistScreen` composable
- [ ] Load all watchlist items from Room DB
- [ ] Fetch prices for all tickers in parallel (async, coroutines)
- [ ] Show target status badge per item
- [ ] Implement swipe-to-delete with confirmation dialog
- [ ] Implement "Refresh All" button
- [ ] Long press → edit note dialog

### Phase 8: Settings Screen (Days 19–20)

- [ ] Build `SettingsScreen` composable
- [ ] Dark mode toggle (use DataStore for persistence)
- [ ] Primary currency preference (EUR/USD display order)
- [ ] Auto-refresh toggle and interval selector
- [ ] Financial disclaimer full-text viewer
- [ ] Clear cache button

### Phase 9: Polish & Error Handling (Days 21–23)

- [ ] Add network connectivity check and offline banner
- [ ] Implement graceful degradation (cached data + staleness warning)
- [ ] Add "Market Closed" state handling
- [ ] Add first-launch disclaimer screen (must tap "I Understand")
- [ ] Add loading skeletons for all async content
- [ ] Test all edge cases from Section 12
- [ ] Fix all layout issues on different screen sizes (test on 5", 6", tablet)

### Phase 10: Testing & Release (Days 24–28)

- [ ] Run full flow test with real tickers: SMCI, NVDA, TSLA, AAPL
- [ ] Verify all acceptance criteria from Section 15
- [ ] Fix any bugs found
- [ ] Perform dark mode review on all screens
- [ ] Check accessibility (font scaling, touch targets)
- [ ] Generate signed APK / App Bundle
- [ ] (Optional) Publish to Google Play internal test track

---

### Total MVP Timeline: ~4 weeks (1 developer)

| Phase | Days | Deliverable |
|---|---|---|
| 0 — Setup | 1–2 | Project scaffolding, API keys |
| 1 — Data Layer | 3–5 | Working API calls, local DB |
| 2 — Business Logic | 6–7 | All calculations tested |
| 3 — Home Screen | 8–9 | Search + recent list working |
| 4 — Stock Detail | 10–12 | Full price + table view |
| 5 — Manual Calc | 13–14 | Freestanding calculator |
| 6 — Advisor Trade | 15–16 | Advisor input + P&L |
| 7 — Watchlist | 17–18 | Save, refresh, notes |
| 8 — Settings | 19–20 | Dark mode, preferences |
| 9 — Polish | 21–23 | Error handling, UX polish |
| 10 — Testing | 24–28 | QA, bugfix, APK |

---

*End of PRD — EuroTrade Calculator v1.0*
