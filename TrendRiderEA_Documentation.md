# TrendRiderEA - Advanced MT5 Expert Advisor for EURUSD

## Overview

TrendRiderEA is a sophisticated Expert Advisor specifically designed for trading the EURUSD pair on IC Markets MT5. It combines traditional technical analysis with machine learning capabilities to provide adaptive and predictive trading strategies.

## Key Features

### 🤖 Machine Learning & Adaptation
- **Adaptive Learning System**: Learns from profitable and losing trades to improve future performance
- **Performance Tracking**: Continuously monitors win rate, profit factor, and risk metrics
- **Parameter Optimization**: Automatically adjusts trading parameters based on market conditions
- **Neural Network Integration**: Simple pattern recognition neural network for signal enhancement

### 📊 Technical Analysis
- **Multi-Timeframe Confirmation**: Validates signals across multiple timeframes (H4, D1)
- **Advanced Trend Detection**: Uses multiple moving averages with dynamic periods
- **Quality Trade Filters**: RSI, Stochastic, and ATR-based filters to improve signal quality
- **Pattern Recognition**: Identifies key candlestick patterns (Doji, Hammer, Engulfing)

### 🛡️ Risk Management
- **Dynamic Position Sizing**: Automatically calculates lot size based on risk percentage
- **Maximum Drawdown Protection**: Stops trading if drawdown exceeds set limit
- **Trailing Stops**: Automatically adjusts stop losses to lock in profits
- **Partial Profit Taking**: Closes 50% of position at 50% of take profit target
- **Spread Control**: Avoids trading during high spread conditions

### ⚡ Advanced Features
- **News Avoidance**: Built-in economic news filter to avoid high-impact events
- **Market Session Filtering**: Trades only during optimal market hours
- **Volatility Adaptation**: Adjusts strategy based on current market volatility
- **Multi-Position Management**: Can manage up to 3 concurrent positions

## Installation Instructions

### 1. Download and Setup
1. Download the `TrendRiderEA.mq5` and `TrendRiderUtils.mqh` files
2. Place `TrendRiderEA.mq5` in your `MetaTrader 5/MQL5/Experts/` folder
3. Place `TrendRiderUtils.mqh` in your `MetaTrader 5/MQL5/Include/` folder
4. Restart MetaTrader 5 or refresh the Navigator window

### 2. Compilation
1. Open MetaEditor (F4 in MT5)
2. Open `TrendRiderEA.mq5`
3. Press F7 or click "Compile" to compile the EA
4. Ensure no compilation errors occur

### 3. Optimization for IC Markets
The EA is pre-configured for IC Markets EURUSD with these optimal settings:
- **Minimum Deposit**: $1000 recommended
- **Account Type**: ECN (Raw Spread) accounts preferred
- **Leverage**: 1:500 or higher recommended
- **Symbol**: EURUSD only (do not use on other pairs without testing)

## Configuration Parameters

### Main Settings
| Parameter | Default | Description |
|-----------|---------|-------------|
| LotSize | 0.01 | Fixed lot size (if AutoLotSize is false) |
| AutoLotSize | true | Enable automatic lot size calculation |
| RiskPercent | 2.0 | Risk percentage per trade (of account balance) |
| MagicNumber | 202410 | Unique identifier for EA trades |

### Trend Detection
| Parameter | Default | Description |
|-----------|---------|-------------|
| FastMA_Period | 21 | Fast moving average period |
| SlowMA_Period | 55 | Slow moving average period |
| TrendMA_Period | 200 | Main trend moving average period |
| MA_Method | EMA | Moving average calculation method |

### Multi-Timeframe
| Parameter | Default | Description |
|-----------|---------|-------------|
| HTF1 | H4 | Higher timeframe 1 for confirmation |
| HTF2 | D1 | Higher timeframe 2 for confirmation |
| RequireHTFConfirm | true | Require higher timeframe trend confirmation |

### Risk Management
| Parameter | Default | Description |
|-----------|---------|-------------|
| MaxSpreadPips | 3.0 | Maximum allowed spread in pips |
| StopLossPips | 50.0 | Stop loss distance in pips |
| TakeProfitPips | 150.0 | Take profit distance in pips |
| TrailingStopPips | 30.0 | Trailing stop distance in pips |
| MaxDrawdownPercent | 10.0 | Maximum allowed drawdown percentage |

### Trade Filters
| Parameter | Default | Description |
|-----------|---------|-------------|
| MinBarsSinceNews | 3 | Minimum bars to wait after news events |
| AvoidFridayTrades | true | Avoid opening trades on Friday afternoons |
| TradingStartHour | 8 | Trading session start hour (GMT) |
| TradingEndHour | 18 | Trading session end hour (GMT) |

### Machine Learning
| Parameter | Default | Description |
|-----------|---------|-------------|
| EnableML | true | Enable machine learning features |
| LearningPeriod | 100 | Number of trades for learning period |
| AdaptationRate | 0.1 | Learning rate for parameter adaptation |
| OptimizeParameters | true | Enable automatic parameter optimization |

## Strategy Logic

### Entry Conditions
1. **Primary Signal**: Fast MA crosses above/below Slow MA
2. **Trend Filter**: Price must be above/below 200 EMA for long/short trades
3. **Multi-Timeframe**: Higher timeframes must confirm the trend direction
4. **Quality Filters**: 
   - RSI not in overbought/oversold zones
   - Stochastic confirms the direction
   - ATR indicates adequate volatility
5. **Timing Filters**: Within trading hours, avoid news times
6. **Signal Strength**: Minimum strength of 7/10 required

### Exit Conditions
- **Take Profit**: Fixed TP level (default 150 pips)
- **Stop Loss**: Fixed SL level (default 50 pips)
- **Trailing Stop**: Activated after position moves favorably
- **Partial Close**: 50% closed at 50% of TP target
- **Maximum Drawdown**: All positions closed if drawdown exceeds limit

### Machine Learning Adaptation
- **Success Rate Tracking**: Monitors win/loss ratio over recent trades
- **Adaptive Multiplier**: Adjusts signal strength requirements based on performance
- **Parameter Optimization**: Fine-tunes MA periods and filters based on results
- **Market Condition Recognition**: Adapts to different market states (trending/ranging)

## Performance Optimization

### Recommended Settings for Different Account Sizes
| Account Size | Risk % | Lot Calculation | Max Positions |
|--------------|--------|-----------------|---------------|
| $1,000 - $5,000 | 1.5% | Auto | 2 |
| $5,000 - $10,000 | 2.0% | Auto | 3 |
| $10,000+ | 2.5% | Auto | 3 |

### Backtesting Recommendations
1. **Test Period**: Minimum 12 months of historical data
2. **Data Quality**: Use high-quality tick data from IC Markets
3. **Spread Settings**: Set realistic spread (1.5-2.0 pips average)
4. **Optimization**: Run optimization on key parameters every quarter

## Risk Warnings

⚠️ **Important Risk Disclaimers**:
- This EA is designed specifically for EURUSD on IC Markets
- Past performance does not guarantee future results
- Always test thoroughly on a demo account before live trading
- Never risk more than you can afford to lose
- Monitor the EA regularly and be prepared to intervene if needed
- Market conditions can change, requiring parameter adjustments

## Monitoring and Maintenance

### Daily Checks
- [ ] Verify EA is active and trading
- [ ] Check current drawdown levels
- [ ] Review any error messages in the logs
- [ ] Monitor spread conditions

### Weekly Reviews
- [ ] Analyze trade performance and win rate
- [ ] Check if machine learning adaptations are working
- [ ] Review and adjust risk parameters if needed
- [ ] Update economic calendar for news avoidance

### Monthly Optimization
- [ ] Run strategy tester optimization
- [ ] Analyze performance across different market conditions
- [ ] Consider adjusting machine learning parameters
- [ ] Review overall portfolio performance

## Support and Updates

For questions, support, or updates regarding TrendRiderEA:
- Monitor the EA's performance logs for any warnings or errors
- Keep MetaTrader 5 and the terminal updated
- Regular backtesting is recommended to ensure continued effectiveness

## Version History
- **v1.00**: Initial release with full feature set
  - Multi-timeframe trend analysis
  - Machine learning integration
  - Advanced risk management
  - Pattern recognition system

---

**Disclaimer**: Trading forex involves substantial risk and may not be suitable for all investors. The high degree of leverage can work against you as well as for you. Before deciding to trade forex, you should carefully consider your investment objectives, level of experience, and risk appetite.
