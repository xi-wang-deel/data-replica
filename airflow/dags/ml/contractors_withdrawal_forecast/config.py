##################
### RUN PARAMS ###
##################
IS_RUN_MODE_FORECAST = True  # Parameters defining if we should forecast or compare vs actuals.
FLUSH_OUTPUT = False
IS_SAVE_TO_SNOWFLAKE = True

###################
### DATA INPUTS ###
###################
LIST_EXEC_PARAMS = [
    {
        'required_agg': 'payment_method_and_currency',
        'agg_column': 'previous_payout_custom_payment_method_and_currency',
        'agg_column_force_run': [],
        'n_top_records': 25,
    },
    {
        'required_agg': 'financial_account',
        'agg_column': 'previous_payout_financial_account_id',
        'agg_column_force_run': [],
        'n_top_records': 25,
    },
    {
        'required_agg': 'payin_currency',
        'agg_column': 'payin_currency',
        'agg_column_force_run': [],
        'n_top_records': 25,
    },
    {
        'required_agg': 'payout_currency',
        'agg_column': 'previous_payout_currency',
        'agg_column_force_run': [],
        'n_top_records': 25,
    }
]

TARGET_COLUMN = 'sum_amount_usd'  # Target column of the forecast

############
### MISC ###
############
VERSION_NAME = 'mvp'  # Name of the version - used for tree structure.
DISPLAY_PLOT = False

####################
### DATA INPUTS ###
####################
INPUT_DB = 'analytics'
INPUT_SCHEMA = 'treasury'
INPUT_QUERY_PAY_IN_TABLE_NAME = 'ic_forecast_model_input_payin_agg'
INPUT_QUERY_PAY_OUT_TABLE_NAME = 'ic_forecast_model_input_payout_actual_agg'
INPUT_QUERY_DUE_PAYMENT_TABLE_NAME = 'ic_forecast_model_input_due_payment_agg'
INPUT_QUERY_PAY_IN_TO_PAYOUT_TABLE_NAME = 'ic_forecast_model_input_payin_to_payout_agg'

####################
### DATA OUTPUTS ###
####################
OUTPUT_DB = 'dev_transformation'
OUTPUT_SCHEMA = 'machine_learning_deel'
OUTPUT_TABLE_LIST = {
    'daily_payin': 'ic_forecast_model_output_daily_payin_snapshot',
    'daily_payout': 'ic_forecast_model_output_daily_payout_snapshot',
    'monthly_payin': 'ic_forecast_model_output_monthly_payin_snapshot',
    'monthly_payout': 'ic_forecast_model_output_monthly_payout_snapshot'
}

OUTPUT_PATH_LIST = {
    'daily_path_valley_with_actuals': f"output/forecast_performance/daily/{VERSION_NAME}/valley/",
    'monthly_path_valley_with_actuals': f"output/forecast_performance/monthly/{VERSION_NAME}/valley/",
    'daily_path_peak_with_actuals': f"output/forecast_performance/daily/{VERSION_NAME}/peak/",
    'monthly_path_peak_with_actuals': f"output/forecast_performance/monthly/{VERSION_NAME}/peak/",
    'daily_path_valley_without_actuals': f"output/forecast/daily/{VERSION_NAME}/valley/",
    'monthly_path_valley_without_actuals': f"output/forecast/monthly/{VERSION_NAME}/valley/",
    'daily_path_peak_without_actuals': f"output/forecast/daily/{VERSION_NAME}/peak/",
    'monthly_path_peak_without_actuals': f"output/forecast/monthly/{VERSION_NAME}/peak/",
    'consolidated_path_with_actuals': f'output/forecast_performance/consolidated/{VERSION_NAME}/',
    'consolidated_path_without_actuals': f'output/forecast/consolidated/{VERSION_NAME}/'
}

#############
### DATES ###
#############
DATE_START_TRAINING = '2023-01-01'  # Start date of the dataset
TOP_AGG_COLUMN_DATE_FILTER = ('2024-10-01', '2024-11-01')  # Filter to determine the list of agg to forecast
LIST_DATE_FORECAST_INTERVAL = [
    # ('2024-01-01', '2024-02-01'),
    # ('2024-02-01', '2024-03-01'),
    # ('2024-03-01', '2024-04-01'),
    # ('2024-04-01', '2024-05-01'),
    # ('2024-05-01', '2024-06-01'),
    # ('2024-06-01', '2024-07-01'),
    # ('2024-07-01', '2024-08-01'),
    # ('2024-08-01', '2024-09-01'),
    # ('2024-09-01', '2024-10-01'),
    ('2024-10-01', '2024-11-01'),
    ('2024-11-01', '2024-12-01'),
    ('2024-12-01', '2025-01-01'),
    ('2025-01-01', '2025-02-01'),
]
