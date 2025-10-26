//+------------------------------------------------------------------+
//|                                            TrendRiderUtils.mqh  |
//|                                  Copyright 2024, TrendRider Team |
//|                                    Utility functions for EA      |
//+------------------------------------------------------------------+

#property copyright "Copyright 2024, TrendRider Team"
#property version   "1.00"
#property strict

//--- Market analysis utilities
class CMarketAnalysis
{
public:
    static bool IsNewsTime(datetime current_time, int buffer_minutes = 30);
    static double GetMarketVolatility(string symbol, ENUM_TIMEFRAMES timeframe, int periods = 20);
    static bool IsMarketRanging(string symbol, ENUM_TIMEFRAMES timeframe, double threshold = 0.5);
    static int GetMarketSentiment(string symbol);
    static double GetSupportResistance(string symbol, ENUM_TIMEFRAMES timeframe, bool is_support = true);
};

//--- Risk management utilities
class CRiskManager
{
public:
    static double CalculateOptimalLotSize(double account_balance, double risk_percent, 
                                        double stop_loss_pips, string symbol);
    static double GetMaxDrawdownPercent(int magic_number);
    static bool IsRiskAcceptable(double current_exposure, double max_risk_percent);
    static double AdjustLotSizeForVolatility(double base_lot, double current_atr, double avg_atr);
    static int GetMaxAllowedPositions(double account_balance, double risk_per_trade);
};

//--- Performance tracking
class CPerformanceTracker
{
private:
    struct PerformanceData {
        datetime date;
        double profit;
        double drawdown;
        int trades_count;
        double success_rate;
    };
    
    PerformanceData daily_performance[];
    
public:
    void AddTrade(double profit, bool was_profitable);
    double GetWinRate(int days = 30);
    double GetAverageProfit(int days = 30);
    double GetProfitFactor(int days = 30);
    double GetSharpeRatio(int days = 30);
    void SavePerformanceData();
    void LoadPerformanceData();
};

//--- Neural network for pattern recognition
class CSimpleNeuralNetwork
{
private:
    double weights_input_hidden[];
    double weights_hidden_output[];
    double hidden_layer[];
    double learning_rate;
    int input_size;
    int hidden_size;
    int output_size;
    
public:
    CSimpleNeuralNetwork(int input_sz, int hidden_sz, int output_sz, double lr = 0.01);
    ~CSimpleNeuralNetwork();
    
    double Predict(double &inputs[]);
    void Train(double &inputs[], double expected_output);
    void SaveWeights(string filename);
    void LoadWeights(string filename);
    
private:
    double Sigmoid(double x);
    double SigmoidDerivative(double x);
};

//--- Implementation of market analysis functions
bool CMarketAnalysis::IsNewsTime(datetime current_time, int buffer_minutes = 30)
{
    //--- High impact news times (GMT) - Major economic releases
    //--- This is a simplified version - in practice, you'd use an economic calendar API
    
    MqlDateTime dt;
    TimeToStruct(current_time, dt);
    
    //--- Avoid major news times
    int hour = dt.hour;
    int minute = dt.min;
    int day_of_week = dt.day_of_week;
    
    //--- USD news times (convert to your broker's GMT offset if needed)
    if(day_of_week >= 1 && day_of_week <= 5) // Monday to Friday
    {
        //--- 8:30 AM EST (13:30 GMT) - Major US releases
        if((hour == 13 && minute >= (30 - buffer_minutes)) || 
           (hour == 14 && minute <= buffer_minutes))
            return true;
            
        //--- 10:00 AM EST (15:00 GMT) - Additional US releases
        if((hour == 14 && minute >= (60 - buffer_minutes)) || 
           (hour == 15 && minute <= buffer_minutes))
            return true;
            
        //--- 2:00 PM EST (19:00 GMT) - FOMC meetings (when applicable)
        if((hour == 18 && minute >= (60 - buffer_minutes)) || 
           (hour == 19 && minute <= buffer_minutes))
            return true;
    }
    
    return false;
}

double CMarketAnalysis::GetMarketVolatility(string symbol, ENUM_TIMEFRAMES timeframe, int periods = 20)
{
    int atr_handle = iATR(symbol, timeframe, periods);
    if(atr_handle == INVALID_HANDLE)
        return 0.0;
    
    double atr_values[];
    ArraySetAsSeries(atr_values, true);
    
    if(CopyBuffer(atr_handle, 0, 0, 1, atr_values) > 0)
    {
        IndicatorRelease(atr_handle);
        return atr_values[0];
    }
    
    IndicatorRelease(atr_handle);
    return 0.0;
}

bool CMarketAnalysis::IsMarketRanging(string symbol, ENUM_TIMEFRAMES timeframe, double threshold = 0.5)
{
    //--- Use ADX to determine if market is trending or ranging
    int adx_handle = iADX(symbol, timeframe, 14);
    if(adx_handle == INVALID_HANDLE)
        return false;
    
    double adx_values[];
    ArraySetAsSeries(adx_values, true);
    
    if(CopyBuffer(adx_handle, 0, 0, 1, adx_values) > 0)
    {
        IndicatorRelease(adx_handle);
        return adx_values[0] < 25.0; // ADX below 25 indicates ranging market
    }
    
    IndicatorRelease(adx_handle);
    return false;
}

//--- Risk Manager Implementation
double CRiskManager::CalculateOptimalLotSize(double account_balance, double risk_percent, 
                                           double stop_loss_pips, string symbol)
{
    CSymbolInfo sym;
    if(!sym.Name(symbol))
        return 0.0;
    
    double risk_amount = account_balance * risk_percent / 100.0;
    double pip_value = sym.TickValue() * 10; // Convert tick value to pip value
    double lot_size = risk_amount / (stop_loss_pips * pip_value);
    
    //--- Normalize to symbol's lot step
    double min_lot = sym.LotsMin();
    double max_lot = sym.LotsMax();
    double lot_step = sym.LotsStep();
    
    lot_size = MathMax(min_lot, MathMin(max_lot, lot_size));
    lot_size = NormalizeDouble(lot_size / lot_step, 0) * lot_step;
    
    return lot_size;
}

double CRiskManager::GetMaxDrawdownPercent(int magic_number)
{
    double max_balance = 0.0;
    double current_balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double max_drawdown = 0.0;
    
    //--- Get historical balance data (simplified)
    //--- In practice, you'd track this over time
    HistorySelect(0, TimeCurrent());
    
    int total_deals = HistoryDealsTotal();
    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);
        if(HistoryDealGetInteger(ticket, DEAL_MAGIC) == magic_number)
        {
            double deal_profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
            current_balance += deal_profit; // Reconstruct balance progression
            
            if(current_balance > max_balance)
                max_balance = current_balance;
            
            double current_dd = (max_balance - current_balance) / max_balance * 100.0;
            if(current_dd > max_drawdown)
                max_drawdown = current_dd;
        }
    }
    
    return max_drawdown;
}

//--- Simple Neural Network Implementation
CSimpleNeuralNetwork::CSimpleNeuralNetwork(int input_sz, int hidden_sz, int output_sz, double lr = 0.01)
{
    input_size = input_sz;
    hidden_size = hidden_sz;
    output_size = output_sz;
    learning_rate = lr;
    
    //--- Initialize weights randomly
    ArrayResize(weights_input_hidden, input_size * hidden_size);
    ArrayResize(weights_hidden_output, hidden_size * output_size);
    ArrayResize(hidden_layer, hidden_size);
    
    //--- Random initialization
    MathSrand((uint)TimeCurrent());
    for(int i = 0; i < ArraySize(weights_input_hidden); i++)
        weights_input_hidden[i] = (MathRand() / 32767.0 - 0.5) * 2.0;
    
    for(int i = 0; i < ArraySize(weights_hidden_output); i++)
        weights_hidden_output[i] = (MathRand() / 32767.0 - 0.5) * 2.0;
}

CSimpleNeuralNetwork::~CSimpleNeuralNetwork()
{
    ArrayFree(weights_input_hidden);
    ArrayFree(weights_hidden_output);
    ArrayFree(hidden_layer);
}

double CSimpleNeuralNetwork::Predict(double &inputs[])
{
    if(ArraySize(inputs) != input_size)
        return 0.0;
    
    //--- Forward pass through hidden layer
    for(int h = 0; h < hidden_size; h++)
    {
        double sum = 0.0;
        for(int i = 0; i < input_size; i++)
        {
            sum += inputs[i] * weights_input_hidden[i * hidden_size + h];
        }
        hidden_layer[h] = Sigmoid(sum);
    }
    
    //--- Forward pass through output layer
    double output = 0.0;
    for(int h = 0; h < hidden_size; h++)
    {
        output += hidden_layer[h] * weights_hidden_output[h];
    }
    
    return Sigmoid(output);
}

void CSimpleNeuralNetwork::Train(double &inputs[], double expected_output)
{
    //--- Forward pass
    double prediction = Predict(inputs);
    
    //--- Calculate error
    double output_error = expected_output - prediction;
    
    //--- Backward pass - simplified backpropagation
    double output_delta = output_error * SigmoidDerivative(prediction);
    
    //--- Update hidden to output weights
    for(int h = 0; h < hidden_size; h++)
    {
        weights_hidden_output[h] += learning_rate * output_delta * hidden_layer[h];
    }
    
    //--- Calculate hidden layer errors and update input to hidden weights
    for(int h = 0; h < hidden_size; h++)
    {
        double hidden_error = output_delta * weights_hidden_output[h];
        double hidden_delta = hidden_error * SigmoidDerivative(hidden_layer[h]);
        
        for(int i = 0; i < input_size; i++)
        {
            weights_input_hidden[i * hidden_size + h] += learning_rate * hidden_delta * inputs[i];
        }
    }
}

double CSimpleNeuralNetwork::Sigmoid(double x)
{
    return 1.0 / (1.0 + MathExp(-x));
}

double CSimpleNeuralNetwork::SigmoidDerivative(double x)
{
    return x * (1.0 - x);
}

//--- Advanced pattern recognition functions
class CPatternRecognition
{
public:
    static bool IsDojiCandle(string symbol, ENUM_TIMEFRAMES timeframe, int shift = 0);
    static bool IsHammerCandle(string symbol, ENUM_TIMEFRAMES timeframe, int shift = 0);
    static bool IsEngulfingPattern(string symbol, ENUM_TIMEFRAMES timeframe, int shift = 0);
    static bool IsDivergence(string symbol, ENUM_TIMEFRAMES timeframe, int rsi_period = 14);
    static double GetFibonacciLevel(double high, double low, double level = 0.618);
};

bool CPatternRecognition::IsDojiCandle(string symbol, ENUM_TIMEFRAMES timeframe, int shift = 0)
{
    double open = iOpen(symbol, timeframe, shift);
    double close = iClose(symbol, timeframe, shift);
    double high = iHigh(symbol, timeframe, shift);
    double low = iLow(symbol, timeframe, shift);
    
    if(high == low) return false; // Avoid division by zero
    
    double body_size = MathAbs(close - open);
    double total_range = high - low;
    double body_ratio = body_size / total_range;
    
    return body_ratio < 0.1; // Body is less than 10% of total range
}

bool CPatternRecognition::IsHammerCandle(string symbol, ENUM_TIMEFRAMES timeframe, int shift = 0)
{
    double open = iOpen(symbol, timeframe, shift);
    double close = iClose(symbol, timeframe, shift);
    double high = iHigh(symbol, timeframe, shift);
    double low = iLow(symbol, timeframe, shift);
    
    double body_size = MathAbs(close - open);
    double lower_shadow = MathMin(open, close) - low;
    double upper_shadow = high - MathMax(open, close);
    
    //--- Hammer conditions
    return (lower_shadow > body_size * 2 && upper_shadow < body_size * 0.5);
}

//--- Market state analyzer
class CMarketState
{
public:
    enum MARKET_STATE
    {
        MARKET_TRENDING_UP,
        MARKET_TRENDING_DOWN,
        MARKET_RANGING,
        MARKET_VOLATILE,
        MARKET_QUIET
    };
    
    static MARKET_STATE GetCurrentState(string symbol, ENUM_TIMEFRAMES timeframe);
    static double GetTrendStrength(string symbol, ENUM_TIMEFRAMES timeframe);
    static bool IsMarketOpen(string symbol);
    static double GetAverageSpread(string symbol, int periods = 20);
};

CMarketState::MARKET_STATE CMarketState::GetCurrentState(string symbol, ENUM_TIMEFRAMES timeframe)
{
    //--- Get ADX for trend strength
    int adx_handle = iADX(symbol, timeframe, 14);
    double adx[];
    ArraySetAsSeries(adx, true);
    CopyBuffer(adx_handle, 0, 0, 1, adx);
    
    //--- Get MA for trend direction
    int ma_handle = iMA(symbol, timeframe, 50, 0, MODE_EMA, PRICE_CLOSE);
    double ma[];
    ArraySetAsSeries(ma, true);
    CopyBuffer(ma_handle, 0, 0, 2, ma);
    
    double current_price = SymbolInfoDouble(symbol, SYMBOL_BID);
    double atr = CMarketAnalysis::GetMarketVolatility(symbol, timeframe);
    
    IndicatorRelease(adx_handle);
    IndicatorRelease(ma_handle);
    
    //--- Determine state
    if(adx[0] > 25) // Strong trend
    {
        if(current_price > ma[0] && ma[0] > ma[1])
            return MARKET_TRENDING_UP;
        else if(current_price < ma[0] && ma[0] < ma[1])
            return MARKET_TRENDING_DOWN;
    }
    
    if(atr > CMarketAnalysis::GetMarketVolatility(symbol, timeframe, 50) * 1.5)
        return MARKET_VOLATILE;
    else if(atr < CMarketAnalysis::GetMarketVolatility(symbol, timeframe, 50) * 0.5)
        return MARKET_QUIET;
    
    return MARKET_RANGING;
}
