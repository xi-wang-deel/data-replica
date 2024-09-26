##################
### RUN PARAMS ###
##################
IS_RUN_MODE_FORECAST = True  # Parameters defining if we should forecast or compare vs actuals.
FLUSH_OUTPUT = False
IS_SAVE_TO_SNOWFLAKE = True
AGG_COLUMN_FORCE_RUN = []
N_TOP_ACCOUNTS = 3

###################
### DATA INPUTS ###
###################
# or currencies - Define which aggregation are we using(financial_account or currencies)
REQUIRED_AGG = 'financial_account'
AGG_COLUMN = 'previous_payout_financial_account_id'  # Column used for the aggregation
TARGET_COLUMN = 'sum_amount_usd'  # Target column of the forecast

############
### MISC ###
############
VERSION_NAME = 'mvp'  # Name of the version - used for tree structure.
DISPLAY_PLOT = False

####################
### DATA OUTPUTS ###
####################
OUTPUT_DB = 'dev_transformation'
OUTPUT_SCHEMA = 'machine_learning_deel'
OUTPUT_TABLE_LIST = {
    'daily_payin': 'ic_forecast_model_output_daily_payin',
    'daily_payout': 'ic_forecast_model_output_daily_payout',
    'monthly_payin': 'ic_forecast_model_output_monthly_payin',
    'monthly_payout_1d': 'ic_forecast_model_output_monthly_payout_error_one_day',
    'monthly_payout_3d': 'ic_forecast_model_output_monthly_payout_error_three_day',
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
# Filter to determine which are the financial account to forecast from
TOP_FINANCIAL_ACCOUNT_DATE_FILTER = ('2024-06-01', '2024-07-01')
LIST_DATE_FORECAST_INTERVAL = [
                                # ('2024-03-01', '2024-04-01'),
                                ('2024-04-01', '2024-05-01'),
                                # ('2024-05-01', '2024-06-01'),
                                # ('2024-06-01', '2024-07-01'),
                                # ('2024-07-01', '2024-08-01'),
                                # ('2024-08-01', '2024-09-01'),
                                # ('2024-09-01', '2024-10-01'),
                                # ('2024-10-01', '2024-11-01'),
                                # ('2024-11-01', '2024-12-01'),
                               ]
