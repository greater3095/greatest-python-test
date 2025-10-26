//+------------------------------------------------------------------+
//|                                                TrendRiderEA.mq5  |
//|                                  Copyright 2024, TrendRider Team |
//|                             Specialized for EURUSD on IC Markets |
//+------------------------------------------------------------------+
#property copyright "Copyright 2024, TrendRider Team"
#property link      "https://github.com/trendrider"
#property version   "1.00"
#property strict
#include <Trade\Trade.mqh>
#include <Math\Stat\Math.mqh>

//--- Input Parameters
input group "=== MAIN SETTINGS ==="
input double   LotSize           = 0.01;       // Initial lot size
input bool     AutoLotSize       = true;       // Auto calculate lot size
input double   RiskPercent       = 2.0;        // Risk percentage per trade
input int      MagicNumber       = 202410;     // Magic number

input group "=== TREND DETECTION ==="
input int      FastMA_Period     = 21;         // Fast MA period
input int      SlowMA_Period     = 55;         // Slow MA period
input int      TrendMA_Period    = 200;        // Main trend MA period
input ENUM_MA_METHOD MA_Method   = MODE_EMA;   // Moving Average method
input ENUM_APPLIED_PRICE MA_Price = PRICE_CLOSE; // Applied price

input group "=== MULTI-TIMEFRAME ==="
input ENUM_TIMEFRAMES HTF1       = PERIOD_H4;  // Higher timeframe 1
input ENUM_TIMEFRAMES HTF2       = PERIOD_D1;  // Higher timeframe 2
input bool     RequireHTFConfirm = true;       // Require HTF confirmation

input group "=== RISK MANAGEMENT ==="
input double   MaxSpreadPips     = 3.0;        // Maximum spread in pips
input double   StopLossPips      = 50.0;       // Stop loss in pips
input double   TakeProfitPips    = 150.0;      // Take profit in pips
input double   TrailingStopPips  = 30.0;       // Trailing stop in pips
input double   MaxDrawdownPercent = 10.0;      // Maximum drawdown %

input group "=== TRADE FILTERS ==="
input int      MinBarsSinceNews  = 3;          // Min bars since news
input bool     AvoidFridayTrades  = true;      // Avoid Friday trades
input int      TradingStartHour   = 8;         // Trading start hour (GMT)
input int      TradingEndHour     = 18;        // Trading end hour (GMT)

input group "=== MACHINE LEARNING ==="
input bool     EnableML          = true;       // Enable ML features
input int      LearningPeriod    = 100;        // Learning period (trades)
input double   AdaptationRate    = 0.1;        // Learning rate
input bool     OptimizeParameters = true;     // Auto optimize parameters

//--- Global Variables
CTrade         trade;
CPositionInfo  position;
CAccountInfo   account;
CSymbolInfo    symbol;

//--- ML and Adaptive Variables
struct TradeResult {
    datetime time;
    double   entry_price;
    double   exit_price;
    double   profit;
    int      signal_strength;
    double   atr_at_entry;
    bool     was_profitable;
};

TradeResult trade_history[];
int         total_trades = 0;
double      current_drawdown = 0.0;
double      max_drawdown = 0.0;
double      adaptive_multiplier = 1.0;
double      success_rate = 0.0;

//--- Technical Indicators
int handle_fast_ma, handle_slow_ma, handle_trend_ma;
int handle_atr, handle_rsi, handle_stoch;
int handle_htf1_ma, handle_htf2_ma;

//--- Buffers
double fast_ma[], slow_ma[], trend_ma[];
double atr_values[], rsi_values[], stoch_main[], stoch_signal[];
double htf1_ma[], htf2_ma[];

//--- Timing variables
datetime last_trade_time = 0;
datetime last_analysis_time = 0;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    //--- Set symbol
    if(!symbol.Name(_Symbol))
        return(INIT_FAILED);
        
    //--- Initialize trade class
    trade.SetExpertMagicNumber(MagicNumber);
    trade.SetDeviationInPoints(10);
    trade.SetTypeFilling(ORDER_FILLING_FOK);
    
    //--- Initialize indicators
    handle_fast_ma = iMA(_Symbol, PERIOD_CURRENT, FastMA_Period, 0, MA_Method, MA_Price);
    handle_slow_ma = iMA(_Symbol, PERIOD_CURRENT, SlowMA_Period, 0, MA_Method, MA_Price);
    handle_trend_ma = iMA(_Symbol, PERIOD_CURRENT, TrendMA_Period, 0, MA_Method, MA_Price);
    handle_atr = iATR(_Symbol, PERIOD_CURRENT, 14);
    handle_rsi = iRSI(_Symbol, PERIOD_CURRENT, 14, MA_Price);
    handle_stoch = iStochastic(_Symbol, PERIOD_CURRENT, 14, 3, 3, MODE_SMA, STO_LOWHIGH);
    
    //--- Higher timeframe indicators
    if(RequireHTFConfirm)
    {
        handle_htf1_ma = iMA(_Symbol, HTF1, TrendMA_Period, 0, MA_Method, MA_Price);
        handle_htf2_ma = iMA(_Symbol, HTF2, TrendMA_Period, 0, MA_Method, MA_Price);
    }
    
    //--- Check indicators
    if(handle_fast_ma == INVALID_HANDLE || handle_slow_ma == INVALID_HANDLE || 
       handle_trend_ma == INVALID_HANDLE || handle_atr == INVALID_HANDLE ||
       handle_rsi == INVALID_HANDLE || handle_stoch == INVALID_HANDLE)
    {
        Print("Error creating indicators");
        return(INIT_FAILED);
    }
    
    //--- Initialize arrays
    ArraySetAsSeries(fast_ma, true);
    ArraySetAsSeries(slow_ma, true);
    ArraySetAsSeries(trend_ma, true);
    ArraySetAsSeries(atr_values, true);
    ArraySetAsSeries(rsi_values, true);
    ArraySetAsSeries(stoch_main, true);
    ArraySetAsSeries(stoch_signal, true);
    ArraySetAsSeries(htf1_ma, true);
    ArraySetAsSeries(htf2_ma, true);
    
    //--- Load historical trade data for ML
    LoadTradeHistory();
    
    Print("TrendRiderEA initialized successfully for ", _Symbol);
    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                               |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    //--- Release indicator handles
    if(handle_fast_ma != INVALID_HANDLE) IndicatorRelease(handle_fast_ma);
    if(handle_slow_ma != INVALID_HANDLE) IndicatorRelease(handle_slow_ma);
    if(handle_trend_ma != INVALID_HANDLE) IndicatorRelease(handle_trend_ma);
    if(handle_atr != INVALID_HANDLE) IndicatorRelease(handle_atr);
    if(handle_rsi != INVALID_HANDLE) IndicatorRelease(handle_rsi);
    if(handle_stoch != INVALID_HANDLE) IndicatorRelease(handle_stoch);
    if(handle_htf1_ma != INVALID_HANDLE) IndicatorRelease(handle_htf1_ma);
    if(handle_htf2_ma != INVALID_HANDLE) IndicatorRelease(handle_htf2_ma);
    
    //--- Save trade history for ML
    SaveTradeHistory();
    
    Print("TrendRiderEA deinitialized");
}

//+------------------------------------------------------------------+
//| Expert tick function                                            |
//+------------------------------------------------------------------+
void OnTick()
{
    //--- Check if new bar
    static datetime last_bar_time = 0;
    datetime current_bar_time = iTime(_Symbol, PERIOD_CURRENT, 0);
    
    if(current_bar_time == last_bar_time)
        return;
    last_bar_time = current_bar_time;
    
    //--- Update market info
    symbol.RefreshRates();
    
    //--- Check trading conditions
    if(!IsTradingAllowed())
        return;
    
    //--- Update indicators
    if(!UpdateIndicators())
        return;
    
    //--- Machine learning updates
    if(EnableML)
    {
        UpdateMLModel();
        AdaptParameters();
    }
    
    //--- Risk management
    UpdateDrawdown();
    if(current_drawdown > MaxDrawdownPercent)
    {
        Print("Maximum drawdown reached. Stopping trading.");
        return;
    }
    
    //--- Trade management
    ManageOpenPositions();
    
    //--- Look for new trading opportunities
    int signal = GetTradingSignal();
    
    if(signal != 0 && CanOpenNewTrade())
    {
        double lot_size = CalculateLotSize();
        
        if(signal > 0) // Buy signal
        {
            OpenBuyTrade(lot_size);
        }
        else if(signal < 0) // Sell signal
        {
            OpenSellTrade(lot_size);
        }
    }
}

//+------------------------------------------------------------------+
//| Update all indicators                                           |
//+------------------------------------------------------------------+
bool UpdateIndicators()
{
    //--- Copy indicator buffers
    if(CopyBuffer(handle_fast_ma, 0, 0, 3, fast_ma) < 0 ||
       CopyBuffer(handle_slow_ma, 0, 0, 3, slow_ma) < 0 ||
       CopyBuffer(handle_trend_ma, 0, 0, 3, trend_ma) < 0 ||
       CopyBuffer(handle_atr, 0, 0, 3, atr_values) < 0 ||
       CopyBuffer(handle_rsi, 0, 0, 3, rsi_values) < 0 ||
       CopyBuffer(handle_stoch, 0, 0, 3, stoch_main) < 0 ||
       CopyBuffer(handle_stoch, 1, 0, 3, stoch_signal) < 0)
    {
        return false;
    }
    
    //--- Copy HTF indicators if required
    if(RequireHTFConfirm)
    {
        if(CopyBuffer(handle_htf1_ma, 0, 0, 2, htf1_ma) < 0 ||
           CopyBuffer(handle_htf2_ma, 0, 0, 2, htf2_ma) < 0)
        {
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Get trading signal                                              |
//+------------------------------------------------------------------+
int GetTradingSignal()
{
    //--- Base signal from MA crossover
    int base_signal = 0;
    
    //--- Fast MA vs Slow MA
    if(fast_ma[0] > slow_ma[0] && fast_ma[1] <= slow_ma[1])
        base_signal = 1; // Bullish crossover
    else if(fast_ma[0] < slow_ma[0] && fast_ma[1] >= slow_ma[1])
        base_signal = -1; // Bearish crossover
    
    if(base_signal == 0)
        return 0;
    
    //--- Trend confirmation
    double current_price = symbol.Bid();
    bool bullish_trend = current_price > trend_ma[0];
    bool bearish_trend = current_price < trend_ma[0];
    
    if(base_signal > 0 && !bullish_trend)
        return 0; // No buy in bearish trend
    if(base_signal < 0 && !bearish_trend)
        return 0; // No sell in bullish trend
    
    //--- Higher timeframe confirmation
    if(RequireHTFConfirm)
    {
        bool htf1_bullish = htf1_ma[0] > htf1_ma[1];
        bool htf2_bullish = htf2_ma[0] > htf2_ma[1];
        
        if(base_signal > 0 && (!htf1_bullish || !htf2_bullish))
            return 0;
        if(base_signal < 0 && (htf1_bullish || htf2_bullish))
            return 0;
    }
    
    //--- Additional filters
    if(!PassesQualityFilters(base_signal))
        return 0;
    
    //--- Calculate signal strength
    int signal_strength = CalculateSignalStrength(base_signal);
    
    //--- Apply ML adjustment
    if(EnableML)
    {
        signal_strength = (int)(signal_strength * adaptive_multiplier);
    }
    
    return (signal_strength >= 7) ? base_signal : 0; // Minimum strength threshold
}

//+------------------------------------------------------------------+
//| Quality filters                                                 |
//+------------------------------------------------------------------+
bool PassesQualityFilters(int signal)
{
    //--- RSI filter
    if(signal > 0 && rsi_values[0] > 70) return false; // Overbought
    if(signal < 0 && rsi_values[0] < 30) return false; // Oversold
    
    //--- Stochastic filter
    if(signal > 0 && stoch_main[0] > 80) return false;
    if(signal < 0 && stoch_main[0] < 20) return false;
    
    //--- ATR filter (volatility)
    double atr_avg = (atr_values[0] + atr_values[1] + atr_values[2]) / 3.0;
    if(atr_values[0] < atr_avg * 0.5) return false; // Too low volatility
    if(atr_values[0] > atr_avg * 2.0) return false; // Too high volatility
    
    //--- Spread filter
    double spread = symbol.Spread() * symbol.Point();
    double spread_pips = spread / (symbol.Point() * 10);
    if(spread_pips > MaxSpreadPips) return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Calculate signal strength (1-10)                               |
//+------------------------------------------------------------------+
int CalculateSignalStrength(int base_signal)
{
    int strength = 5; // Base strength
    
    //--- MA slope strength
    double fast_slope = (fast_ma[0] - fast_ma[2]) / (2 * symbol.Point());
    double slow_slope = (slow_ma[0] - slow_ma[2]) / (2 * symbol.Point());
    
    if(base_signal > 0)
    {
        if(fast_slope > 0) strength++;
        if(slow_slope > 0) strength++;
    }
    else
    {
        if(fast_slope < 0) strength++;
        if(slow_slope < 0) strength++;
    }
    
    //--- RSI momentum
    if(base_signal > 0 && rsi_values[0] > 50 && rsi_values[0] > rsi_values[1]) strength++;
    if(base_signal < 0 && rsi_values[0] < 50 && rsi_values[0] < rsi_values[1]) strength++;
    
    //--- Stochastic confirmation
    if(base_signal > 0 && stoch_main[0] > stoch_signal[0]) strength++;
    if(base_signal < 0 && stoch_main[0] < stoch_signal[0]) strength++;
    
    //--- Volatility bonus
    double atr_avg = (atr_values[0] + atr_values[1] + atr_values[2]) / 3.0;
    if(atr_values[0] > atr_avg * 1.2) strength++; // Good volatility
    
    return MathMax(1, MathMin(10, strength));
}

//+------------------------------------------------------------------+
//| Check if trading is allowed                                     |
//+------------------------------------------------------------------+
bool IsTradingAllowed()
{
    //--- Check market hours
    MqlDateTime dt;
    TimeToStruct(TimeCurrent(), dt);
    
    if(dt.hour < TradingStartHour || dt.hour >= TradingEndHour)
        return false;
    
    //--- Avoid Friday trades if enabled
    if(AvoidFridayTrades && dt.day_of_week == 5 && dt.hour >= 15)
        return false;
    
    //--- Check if market is open
    if(!symbol.RefreshRates())
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Check if can open new trade                                     |
//+------------------------------------------------------------------+
bool CanOpenNewTrade()
{
    //--- Check maximum positions
    int total_positions = 0;
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(position.SelectByIndex(i) && position.Magic() == MagicNumber)
            total_positions++;
    }
    
    if(total_positions >= 3) // Maximum 3 positions
        return false;
    
    //--- Minimum time between trades
    if(TimeCurrent() - last_trade_time < 300) // 5 minutes
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Calculate lot size                                              |
//+------------------------------------------------------------------+
double CalculateLotSize()
{
    if(!AutoLotSize)
        return LotSize;
    
    double balance = account.Balance();
    double risk_amount = balance * RiskPercent / 100.0;
    double stop_loss_points = StopLossPips * 10 * symbol.Point();
    double tick_value = symbol.TickValue();
    
    double lot_size = risk_amount / (stop_loss_points * tick_value);
    
    //--- Normalize lot size
    double min_lot = symbol.LotsMin();
    double max_lot = symbol.LotsMax();
    double lot_step = symbol.LotsStep();
    
    lot_size = MathMax(min_lot, MathMin(max_lot, lot_size));
    lot_size = NormalizeDouble(lot_size / lot_step, 0) * lot_step;
    
    //--- Apply ML adjustment
    if(EnableML && success_rate > 0)
    {
        double confidence_multiplier = MathMin(2.0, MathMax(0.5, success_rate * 2.0));
        lot_size *= confidence_multiplier;
        lot_size = NormalizeDouble(lot_size / lot_step, 0) * lot_step;
        lot_size = MathMax(min_lot, MathMin(max_lot, lot_size));
    }
    
    return lot_size;
}

//+------------------------------------------------------------------+
//| Open buy trade                                                  |
//+------------------------------------------------------------------+
void OpenBuyTrade(double lot_size)
{
    double ask = symbol.Ask();
    double sl = ask - StopLossPips * 10 * symbol.Point();
    double tp = ask + TakeProfitPips * 10 * symbol.Point();
    
    if(trade.Buy(lot_size, _Symbol, ask, sl, tp, "TrendRider Buy"))
    {
        last_trade_time = TimeCurrent();
        Print("Buy trade opened: Lot=", lot_size, " Price=", ask, " SL=", sl, " TP=", tp);
    }
    else
    {
        Print("Failed to open buy trade. Error: ", GetLastError());
    }
}

//+------------------------------------------------------------------+
//| Open sell trade                                                 |
//+------------------------------------------------------------------+
void OpenSellTrade(double lot_size)
{
    double bid = symbol.Bid();
    double sl = bid + StopLossPips * 10 * symbol.Point();
    double tp = bid - TakeProfitPips * 10 * symbol.Point();
    
    if(trade.Sell(lot_size, _Symbol, bid, sl, tp, "TrendRider Sell"))
    {
        last_trade_time = TimeCurrent();
        Print("Sell trade opened: Lot=", lot_size, " Price=", bid, " SL=", sl, " TP=", tp);
    }
    else
    {
        Print("Failed to open sell trade. Error: ", GetLastError());
    }
}

//+------------------------------------------------------------------+
//| Manage open positions                                           |
//+------------------------------------------------------------------+
void ManageOpenPositions()
{
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(!position.SelectByIndex(i) || position.Magic() != MagicNumber)
            continue;
        
        //--- Trailing stop
        if(TrailingStopPips > 0)
        {
            double trailing_distance = TrailingStopPips * 10 * symbol.Point();
            
            if(position.PositionType() == POSITION_TYPE_BUY)
            {
                double new_sl = symbol.Bid() - trailing_distance;
                if(new_sl > position.StopLoss() + symbol.Point())
                {
                    trade.PositionModify(position.Ticket(), new_sl, position.TakeProfit());
                }
            }
            else // SELL
            {
                double new_sl = symbol.Ask() + trailing_distance;
                if(new_sl < position.StopLoss() - symbol.Point())
                {
                    trade.PositionModify(position.Ticket(), new_sl, position.TakeProfit());
                }
            }
        }
        
        //--- Partial close logic (close 50% at 50% of TP)
        double profit_points = MathAbs(position.PriceCurrent() - position.PriceOpen()) / symbol.Point();
        double tp_distance = MathAbs(position.TakeProfit() - position.PriceOpen()) / symbol.Point();
        
        if(profit_points >= tp_distance * 0.5 && position.Volume() > symbol.LotsMin())
        {
            double close_volume = NormalizeDouble(position.Volume() / 2, 2);
            if(close_volume >= symbol.LotsMin())
            {
                trade.PositionClosePartial(position.Ticket(), close_volume);
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Update drawdown calculation                                     |
//+------------------------------------------------------------------+
void UpdateDrawdown()
{
    double current_balance = account.Balance();
    double current_equity = account.Equity();
    
    current_drawdown = (current_balance - current_equity) / current_balance * 100.0;
    
    if(current_drawdown > max_drawdown)
        max_drawdown = current_drawdown;
}

//+------------------------------------------------------------------+
//| Machine Learning Functions                                       |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Load trade history for ML                                       |
//+------------------------------------------------------------------+
void LoadTradeHistory()
{
    //--- Load from history deals
    HistorySelect(0, TimeCurrent());
    
    int total_deals = HistoryDealsTotal();
    ArrayResize(trade_history, 0);
    total_trades = 0;
    
    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);
        if(HistoryDealGetInteger(ticket, DEAL_MAGIC) == MagicNumber &&
           HistoryDealGetString(ticket, DEAL_SYMBOL) == _Symbol)
        {
            if(HistoryDealGetInteger(ticket, DEAL_ENTRY) == DEAL_ENTRY_OUT)
            {
                TradeResult result;
                result.time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
                result.exit_price = HistoryDealGetDouble(ticket, DEAL_PRICE);
                result.profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
                result.was_profitable = result.profit > 0;
                
                ArrayResize(trade_history, ArraySize(trade_history) + 1);
                trade_history[ArraySize(trade_history) - 1] = result;
                total_trades++;
            }
        }
    }
    
    //--- Calculate initial success rate
    if(total_trades > 0)
    {
        int profitable_trades = 0;
        for(int i = 0; i < ArraySize(trade_history); i++)
        {
            if(trade_history[i].was_profitable)
                profitable_trades++;
        }
        success_rate = (double)profitable_trades / total_trades;
    }
    
    Print("Loaded ", total_trades, " historical trades. Success rate: ", 
          DoubleToString(success_rate * 100, 1), "%");
}

//+------------------------------------------------------------------+
//| Save trade history                                              |
//+------------------------------------------------------------------+
void SaveTradeHistory()
{
    //--- Implementation depends on MetaTrader's file I/O capabilities
    //--- This is a placeholder for saving ML data
}

//+------------------------------------------------------------------+
//| Update ML model                                                 |
//+------------------------------------------------------------------+
void UpdateMLModel()
{
    if(total_trades < LearningPeriod)
        return;
    
    //--- Analyze recent trades
    int recent_trades = MathMin(20, ArraySize(trade_history));
    if(recent_trades < 10)
        return;
    
    int recent_profitable = 0;
    double total_profit = 0;
    
    for(int i = ArraySize(trade_history) - recent_trades; i < ArraySize(trade_history); i++)
    {
        if(trade_history[i].was_profitable)
            recent_profitable++;
        total_profit += trade_history[i].profit;
    }
    
    double recent_success_rate = (double)recent_profitable / recent_trades;
    double avg_profit = total_profit / recent_trades;
    
    //--- Update adaptive multiplier
    if(recent_success_rate > success_rate)
    {
        adaptive_multiplier += AdaptationRate;
        adaptive_multiplier = MathMin(2.0, adaptive_multiplier);
    }
    else if(recent_success_rate < success_rate * 0.8)
    {
        adaptive_multiplier -= AdaptationRate;
        adaptive_multiplier = MathMax(0.5, adaptive_multiplier);
    }
    
    //--- Update success rate with weighted average
    success_rate = success_rate * 0.7 + recent_success_rate * 0.3;
    
    //--- Log adaptation
    if(TimeCurrent() - last_analysis_time > 3600) // Log hourly
    {
        Print("ML Update - Success Rate: ", DoubleToString(success_rate * 100, 1), 
              "%, Adaptive Multiplier: ", DoubleToString(adaptive_multiplier, 2));
        last_analysis_time = TimeCurrent();
    }
}

//+------------------------------------------------------------------+
//| Adapt parameters based on performance                           |
//+------------------------------------------------------------------+
void AdaptParameters()
{
    if(!OptimizeParameters || total_trades < LearningPeriod)
        return;
    
    //--- Adapt based on recent performance
    if(success_rate < 0.4) // Poor performance
    {
        //--- Increase selectivity
        // This would require dynamic parameter adjustment
        // Implementation depends on specific requirements
    }
    else if(success_rate > 0.7) // Good performance
    {
        //--- Slightly more aggressive
        // Increase position sizing or reduce filters
    }
}

//+------------------------------------------------------------------+
//| Add completed trade to history for ML                          |
//+------------------------------------------------------------------+
void OnTrade()
{
    //--- Check for closed positions
    HistorySelect(TimeCurrent() - 86400, TimeCurrent()); // Last 24 hours
    
    int total_deals = HistoryDealsTotal();
    for(int i = total_deals - 1; i >= 0; i--)
    {
        ulong ticket = HistoryDealGetTicket(i);
        if(HistoryDealGetInteger(ticket, DEAL_MAGIC) != MagicNumber)
            continue;
        if(HistoryDealGetString(ticket, DEAL_SYMBOL) != _Symbol)
            continue;
        if(HistoryDealGetInteger(ticket, DEAL_ENTRY) != DEAL_ENTRY_OUT)
            continue;
        
        //--- Check if this trade is already recorded
        datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
        bool already_recorded = false;
        
        for(int j = 0; j < ArraySize(trade_history); j++)
        {
            if(MathAbs((int)(trade_history[j].time - deal_time)) < 5) // 5 second tolerance
            {
                already_recorded = true;
                break;
            }
        }
        
        if(!already_recorded)
        {
            //--- Add new trade result
            TradeResult result;
            result.time = deal_time;
            result.exit_price = HistoryDealGetDouble(ticket, DEAL_PRICE);
            result.profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
            result.was_profitable = result.profit > 0;
            result.signal_strength = 5; // Default, would be stored during entry
            
            ArrayResize(trade_history, ArraySize(trade_history) + 1);
            trade_history[ArraySize(trade_history) - 1] = result;
            total_trades++;
            
            Print("Trade completed: Profit=", DoubleToString(result.profit, 2), 
                  " Success=", result.was_profitable);
        }
    }
}

//+------------------------------------------------------------------+
