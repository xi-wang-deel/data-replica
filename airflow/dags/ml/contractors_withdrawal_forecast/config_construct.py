from ml.contractors_withdrawal_forecast.config import (
    TARGET_COLUMN,
    FLUSH_OUTPUT,
    TOP_AGG_COLUMN_DATE_FILTER,
    VERSION_NAME,
    IS_SAVE_TO_SNOWFLAKE,
    OUTPUT_DB,
    OUTPUT_SCHEMA,
    OUTPUT_TABLE_LIST,
    OUTPUT_PATH_LIST
)

from ml.contractors_withdrawal_forecast.utils.db.snowflake_db_utils import (
    SnowflakeDBUtils
)


class ConfigConstruct():
    def __init__(self, snowflake_credentials: dict):
        # self.required_agg = REQUIRED_AGG
        # self.agg_column = AGG_COLUMN
        self.required_agg = 'set_at_runtime'
        self.agg_column = 'set_at_runtime'
        self.agg_column_force_run = 'set_at_runtime'

        self.target_column = TARGET_COLUMN
        self.flush_output = FLUSH_OUTPUT
        self.top_agg_column_date_filter = TOP_AGG_COLUMN_DATE_FILTER
        self.version_name = VERSION_NAME

        # Snowflake parameters
        self.is_save_to_snowflake = IS_SAVE_TO_SNOWFLAKE
        self.output_db = OUTPUT_DB
        self.output_schema = OUTPUT_SCHEMA
        self.output_table_list = OUTPUT_TABLE_LIST
        self.output_table_daily_payin = OUTPUT_TABLE_LIST['daily_payin']
        self.output_table_daily_payout = OUTPUT_TABLE_LIST['daily_payout']
        self.output_table_monthly_payin = OUTPUT_TABLE_LIST['monthly_payin']
        self.output_table_monthly_payout_1d = OUTPUT_TABLE_LIST['monthly_payout_1d']
        self.output_table_monthly_payout_3d = OUTPUT_TABLE_LIST['monthly_payout_3d']
        self.snowflake_client = SnowflakeDBUtils(**snowflake_credentials)

        # Local files parameters
        self.output_path_list = OUTPUT_PATH_LIST
        self.daily_path_valley_with_actuals = OUTPUT_PATH_LIST['daily_path_valley_with_actuals']
        self.monthly_path_valley_with_actuals = OUTPUT_PATH_LIST['monthly_path_valley_with_actuals']
        self.daily_path_peak_with_actuals = OUTPUT_PATH_LIST['daily_path_peak_with_actuals']
        self.monthly_path_peak_with_actuals = OUTPUT_PATH_LIST['monthly_path_peak_with_actuals']

        self.daily_path_valley_without_actuals = OUTPUT_PATH_LIST['daily_path_valley_without_actuals']
        self.monthly_path_valley_without_actuals = OUTPUT_PATH_LIST['monthly_path_valley_without_actuals']
        self.daily_path_peak_without_actuals = OUTPUT_PATH_LIST['daily_path_peak_without_actuals']
        self.monthly_path_peak_without_actuals = OUTPUT_PATH_LIST['monthly_path_peak_without_actuals']

        self.consolidated_path_with_actuals = OUTPUT_PATH_LIST['consolidated_path_with_actuals']
        self.consolidated_path_without_actuals = OUTPUT_PATH_LIST['consolidated_path_without_actuals']
