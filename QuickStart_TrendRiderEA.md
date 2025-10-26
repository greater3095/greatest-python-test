# Quick Start Guide - TrendRiderEA

## Installation Steps

### 1. File Placement
```
MetaTrader 5 Folder Structure:
├── MQL5/
│   ├── Experts/
│   │   └── TrendRiderEA.mq5          ← Main EA file
│   └── Include/
│       ├── TrendRiderUtils.mqh       ← Utility functions
│       └── TrendRiderSettings.mqh    ← Configuration file
```

### 2. Quick Setup for IC Markets EURUSD

#### Recommended Account Settings:
- **Account Type**: ECN Raw Spread
- **Minimum Balance**: $1,000
- **Leverage**: 1:500
- **Symbol**: EURUSD only

#### Optimal EA Parameters:
```mql5
// Risk Management
LotSize = 0.01              // If AutoLotSize = false
AutoLotSize = true          // Recommended
RiskPercent = 2.0           // For $1000+ accounts
MaxDrawdownPercent = 8.0    // Conservative setting

// Trading Hours (GMT)
TradingStartHour = 8        // London open
TradingEndHour = 18         // Before NY close

// Timeframes
HTF1 = PERIOD_H4           // 4-hour confirmation
HTF2 = PERIOD_D1           // Daily confirmation
RequireHTFConfirm = true   // Always use
```

## Pre-Flight Checklist

### Before Going Live:
- [ ] Demo tested for at least 2 weeks
- [ ] Positive results in backtesting (12+ months)
- [ ] Account balance sufficient for risk settings
- [ ] VPS or stable internet connection
- [ ] IC Markets Raw Spread account
- [ ] EURUSD symbol available and active
- [ ] EA compiled without errors
- [ ] Correct GMT offset configured

### First Week Monitoring:
- [ ] Check trades daily
- [ ] Monitor spread conditions
- [ ] Verify news avoidance is working
- [ ] Confirm machine learning is adapting
- [ ] Watch for any error messages

## Emergency Procedures

### If Drawdown Exceeds 5%:
1. Reduce RiskPercent to 1.0%
2. Enable conservative preset
3. Monitor closely for 1 week

### If Multiple Losses Occur:
1. Pause EA immediately
2. Review recent market conditions
3. Check for news events that weren't filtered
4. Consider parameter adjustment

### Stop EA Immediately If:
- Drawdown exceeds 10%
- Spread consistently above 3 pips
- Multiple technical errors occur
- Account equity drops below minimum

## Support Quick Reference

### Log Files Location:
```
MetaTrader 5/MQL5/Logs/
└── [date].log
```

### Key Messages to Monitor:
- "TrendRiderEA initialized successfully"
- "ML Update - Success Rate: X%"
- "Maximum drawdown reached"
- Any error codes or compilation messages

### Performance Metrics to Track:
- Daily/Weekly profit/loss
- Win rate percentage
- Maximum drawdown
- Average trade duration
- Spread conditions during trades
