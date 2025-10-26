//+------------------------------------------------------------------+
//|                                      TrendRiderSettings.mqh     |
//|                                  Copyright 2024, TrendRider Team |
//|                                  Configuration and Constants     |
//+------------------------------------------------------------------+

#property copyright "Copyright 2024, TrendRider Team"
#property version   "1.00"

//--- Trading Constants
#define TREND_RIDER_VERSION "1.00"
#define MAX_POSITIONS 3
#define MIN_SIGNAL_STRENGTH 7
#define DEFAULT_SLIPPAGE 10
#define NEWS_BUFFER_MINUTES 30

//--- Risk Management Constants
#define MAX_RISK_PER_TRADE 5.0
#define MIN_RISK_PER_TRADE 0.5
#define DEFAULT_RISK_PERCENT 2.0
#define EMERGENCY_DRAWDOWN_LIMIT 15.0

//--- Technical Analysis Constants
#define MIN_ATR_MULTIPLIER 0.5
#define MAX_ATR_MULTIPLIER 2.0
#define RSI_OVERBOUGHT 70.0
#define RSI_OVERSOLD 30.0
#define STOCH_OVERBOUGHT 80.0
#define STOCH_OVERSOLD 20.0
#define ADX_TREND_THRESHOLD 25.0

//--- Time Constants (GMT hours)
#define ASIAN_SESSION_START 23
#define ASIAN_SESSION_END 8
#define LONDON_SESSION_START 8
#define LONDON_SESSION_END 17
#define NY_SESSION_START 13
#define NY_SESSION_END 22

//--- ML Constants
#define MIN_LEARNING_TRADES 50
#define MAX_LEARNING_TRADES 500
#define DEFAULT_LEARNING_RATE 0.1
#define CONFIDENCE_THRESHOLD 0.6
#define ADAPTATION_FREQUENCY 10 // trades

//--- Optimization presets for different market conditions
struct MarketPreset
{
    string name;
    int fast_ma;
    int slow_ma;
    int trend_ma;
    double risk_percent;
    double stop_loss_pips;
    double take_profit_pips;
    bool require_htf_confirm;
};

//--- Predefined market condition presets
class CMarketPresets
{
public:
    static MarketPreset GetTrendingPreset()
    {
        MarketPreset preset;
        preset.name = "Trending Market";
        preset.fast_ma = 21;
        preset.slow_ma = 55;
        preset.trend_ma = 200;
        preset.risk_percent = 2.5;
        preset.stop_loss_pips = 40;
        preset.take_profit_pips = 120;
        preset.require_htf_confirm = true;
        return preset;
    }
    
    static MarketPreset GetRangingPreset()
    {
        MarketPreset preset;
        preset.name = "Ranging Market";
        preset.fast_ma = 14;
        preset.slow_ma = 28;
        preset.trend_ma = 100;
        preset.risk_percent = 1.5;
        preset.stop_loss_pips = 30;
        preset.take_profit_pips = 60;
        preset.require_htf_confirm = false;
        return preset;
    }
    
    static MarketPreset GetVolatilePreset()
    {
        MarketPreset preset;
        preset.name = "Volatile Market";
        preset.fast_ma = 10;
        preset.slow_ma = 20;
        preset.trend_ma = 50;
        preset.risk_percent = 1.0;
        preset.stop_loss_pips = 60;
        preset.take_profit_pips = 180;
        preset.require_htf_confirm = true;
        return preset;
    }
    
    static MarketPreset GetConservativePreset()
    {
        MarketPreset preset;
        preset.name = "Conservative";
        preset.fast_ma = 34;
        preset.slow_ma = 89;
        preset.trend_ma = 200;
        preset.risk_percent = 1.0;
        preset.stop_loss_pips = 50;
        preset.take_profit_pips = 200;
        preset.require_htf_confirm = true;
        return preset;
    }
};

//--- IC Markets specific settings
class CICMarketSettings
{
public:
    static double GetTypicalSpread() { return 1.8; } // Average EURUSD spread in pips
    static double GetMaxAcceptableSpread() { return 3.5; } // Maximum spread to allow trading
    static int GetMinStopLevel() { return 20; } // Minimum stop level in points
    static double GetCommissionPerLot() { return 7.0; } // USD commission per lot (round trip)
    static string GetServerTimeZone() { return "GMT+3"; } // IC Markets server timezone
    static double GetSwapLong() { return -8.5; } // Long position swap
    static double GetSwapShort() { return 0.5; } // Short position swap
};

//--- Economic news impact levels
enum NEWS_IMPACT
{
    NEWS_LOW,
    NEWS_MEDIUM,
    NEWS_HIGH
};

//--- News event structure
struct NewsEvent
{
    datetime time;
    string currency;
    string event_name;
    NEWS_IMPACT impact;
    string forecast;
    string previous;
};

//--- Major economic indicators for EURUSD
class CEconomicCalendar
{
private:
    static string major_usd_events[];
    static string major_eur_events[];
    
public:
    static bool IsHighImpactTime(datetime current_time, int buffer_minutes = 30);
    static NEWS_IMPACT GetEventImpact(string event_name);
    static bool AffectsEURUSD(string currency);
    
    //--- High impact USD events
    static void InitializeEvents()
    {
        ArrayResize(major_usd_events, 15);
        major_usd_events[0] = "Non-Farm Payrolls";
        major_usd_events[1] = "FOMC Rate Decision";
        major_usd_events[2] = "CPI";
        major_usd_events[3] = "GDP";
        major_usd_events[4] = "Unemployment Rate";
        major_usd_events[5] = "Core PCE";
        major_usd_events[6] = "ISM Manufacturing";
        major_usd_events[7] = "ISM Services";
        major_usd_events[8] = "Retail Sales";
        major_usd_events[9] = "PPI";
        major_usd_events[10] = "Initial Jobless Claims";
        major_usd_events[11] = "Consumer Confidence";
        major_usd_events[12] = "Industrial Production";
        major_usd_events[13] = "Housing Starts";
        major_usd_events[14] = "Trade Balance";
        
        ArrayResize(major_eur_events, 12);
        major_eur_events[0] = "ECB Rate Decision";
        major_eur_events[1] = "ECB Press Conference";
        major_eur_events[2] = "European CPI";
        major_eur_events[3] = "European GDP";
        major_eur_events[4] = "German IFO";
        major_eur_events[5] = "German ZEW";
        major_eur_events[6] = "European PMI";
        major_eur_events[7] = "German CPI";
        major_eur_events[8] = "European Unemployment";
        major_eur_events[9] = "German GDP";
        major_eur_events[10] = "European Retail Sales";
        major_eur_events[11] = "European Trade Balance";
    }
};

//--- Initialize static arrays
string CEconomicCalendar::major_usd_events[];
string CEconomicCalendar::major_eur_events[];

//--- Position sizing models
enum LOT_SIZING_METHOD
{
    LOT_FIXED,           // Fixed lot size
    LOT_RISK_BASED,      // Based on risk percentage
    LOT_KELLY,           // Kelly Criterion
    LOT_OPTIMAL_F,       // Optimal F
    LOT_VOLATILITY_ADJ   // ATR-adjusted sizing
};

//--- Trade session definitions
struct TradingSession
{
    string name;
    int start_hour;
    int end_hour;
    bool is_active;
    double avg_volatility;
    double avg_spread;
};

class CTradingSessions
{
public:
    static TradingSession GetAsianSession()
    {
        TradingSession session;
        session.name = "Asian";
        session.start_hour = 23;
        session.end_hour = 8;
        session.is_active = true;
        session.avg_volatility = 0.6; // Relative volatility
        session.avg_spread = 2.2;
        return session;
    }
    
    static TradingSession GetLondonSession()
    {
        TradingSession session;
        session.name = "London";
        session.start_hour = 8;
        session.end_hour = 17;
        session.is_active = true;
        session.avg_volatility = 1.0; // Base volatility
        session.avg_spread = 1.5;
        return session;
    }
    
    static TradingSession GetNYSession()
    {
        TradingSession session;
        session.name = "New York";
        session.start_hour = 13;
        session.end_hour = 22;
        session.is_active = true;
        session.avg_volatility = 0.9;
        session.avg_spread = 1.8;
        return session;
    }
    
    static TradingSession GetLondonNYOverlap()
    {
        TradingSession session;
        session.name = "London-NY Overlap";
        session.start_hour = 13;
        session.end_hour = 17;
        session.is_active = true;
        session.avg_volatility = 1.3; // Highest volatility
        session.avg_spread = 1.2; // Best spreads
        return session;
    }
};

//--- Fibonacci levels for support/resistance
class CFibonacciLevels
{
public:
    static double GetRetracementLevel(double high, double low, double level)
    {
        return high - (high - low) * level;
    }
    
    static double GetExtensionLevel(double high, double low, double level)
    {
        return low - (high - low) * level;
    }
    
    //--- Standard Fibonacci levels
    static double LEVEL_236() { return 0.236; }
    static double LEVEL_382() { return 0.382; }
    static double LEVEL_500() { return 0.500; }
    static double LEVEL_618() { return 0.618; }
    static double LEVEL_786() { return 0.786; }
    static double LEVEL_1000() { return 1.000; }
    static double LEVEL_1272() { return 1.272; }
    static double LEVEL_1618() { return 1.618; }
};

//--- Market condition detection thresholds
struct MarketConditionThresholds
{
    double atr_low_threshold;     // Below this = low volatility
    double atr_high_threshold;    // Above this = high volatility
    double adx_ranging_max;       // Below this = ranging market
    double adx_trending_min;      // Above this = trending market
    double rsi_neutral_min;       // RSI neutral zone
    double rsi_neutral_max;       // RSI neutral zone
    int min_bars_for_trend;       // Minimum bars to confirm trend
};

//--- Default thresholds for EURUSD
class CMarketThresholds
{
public:
    static MarketConditionThresholds GetEURUSDThresholds()
    {
        MarketConditionThresholds thresholds;
        thresholds.atr_low_threshold = 0.0008;  // 8 pips
        thresholds.atr_high_threshold = 0.0020; // 20 pips
        thresholds.adx_ranging_max = 25.0;
        thresholds.adx_trending_min = 30.0;
        thresholds.rsi_neutral_min = 40.0;
        thresholds.rsi_neutral_max = 60.0;
        thresholds.min_bars_for_trend = 5;
        return thresholds;
    }
};
