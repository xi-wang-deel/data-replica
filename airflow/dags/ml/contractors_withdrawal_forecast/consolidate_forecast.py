import pandas as pd
from datetime import timedelta
import glob
import os

from ml.contractors_withdrawal_forecast.config_construct import ConfigConstruct
from ml.contractors_withdrawal_forecast.data_operations.data_operations_utils import p05, p10
from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger
from ml.contractors_withdrawal_forecast.queries import (
    PAY_OUT_QUERY_AGG_FINANCIAL_ACCOUNT,
    PAY_OUT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY,
    PAYIN_TO_PAYOUT_QUERY_AGG_FINANCIAL_ACCOUNT,
    PAYIN_TO_PAYOUT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY
)

from ml.contractors_withdrawal_forecast.utils.os.os_utils import OsUtils

logger = get_logger()


class ConsolidateForecast(ConfigConstruct):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)

        os.makedirs(self.consolidated_path_with_actuals, exist_ok=True)
        os.makedirs(self.consolidated_path_without_actuals, exist_ok=True)

        self.daily_payin_file_name = 'daily_payin.csv'
        self.daily_payout_file_name = 'daily_payout.csv'

        self.monthly_payin_file_name = 'monthly_payin.csv'
        self.monthly_payout_one_day_error_file_name = 'monthly_payout_error_1d.csv'
        self.monthly_payout_three_day_error_file_name = 'monthly_payout_error_3d.csv'

        self.peak_correction_ratio = 0.7

    def set_exec_params(self, exec_param: dict):
        self.required_agg = exec_param['required_agg']
        self.agg_column = exec_param['agg_column']
        self.agg_column_force_run = exec_param['agg_column_force_run']

    def cleanup_temp_files(self, is_run_mode_forecast: bool):
        """
        Remove temporary files post execution

        Args:
            is_run_mode_forecast: Indicates if the running strategy includes forecast running

        Reuturns:
            None
        """
        logger.info("Cleaning up temporary output files.")

        if is_run_mode_forecast:
            paths_to_cleanup = [
                self.daily_path_peak_without_actuals,
                self.daily_path_valley_without_actuals,
                self.monthly_path_peak_without_actuals,
                self.monthly_path_valley_without_actuals,
                self.consolidated_path_without_actuals
            ]
        else:
            paths_to_cleanup = [
                self.daily_path_peak_with_actuals,
                self.daily_path_valley_with_actuals,
                self.monthly_path_peak_with_actuals,
                self.monthly_path_valley_with_actuals,
                self.consolidated_path_with_actuals
            ]

        [OsUtils.remove(path=path) for path in paths_to_cleanup]

    def consolidate_results_without_actuals(self, is_run_mode_forecast, df_payin):
        logger.info('==> Start of consolidate_results_without_actuals')
        self.__consolidate_monthly_payin(is_run_mode_forecast)
        df_daily_valley, df_daily_peak = self.__consolidate_daily_payin(is_run_mode_forecast, df_payin=df_payin)
        df_actual_payout = self.__load_actual_payout()
        df_forecast_lag = self.__consolidate_payin_to_payout(
            df_valley=df_daily_valley,
            df_peak=df_daily_peak,
            df_payout=df_actual_payout,
            is_run_mode_forecast=is_run_mode_forecast
        )
        df_forecast_lag

    def consolidate_results_with_actuals(self, is_run_mode_forecast, df_payin):
        logger.info('==> Start of consolidate_results_with_actuals')
        self.__consolidate_monthly_payin(is_run_mode_forecast)
        df_daily_valley, df_daily_peak = self.__consolidate_daily_payin(is_run_mode_forecast)
        df_forecast_lag = self.__consolidate_payin_to_payout(
            df_valley=df_daily_valley,
            df_peak=df_daily_peak,
            is_run_mode_forecast=is_run_mode_forecast
        )

        self.__compute_errors(df_forecast_lag)

    def __consolidate_daily_payin(self, is_run_mode_forecast, df_payin):
        logger.info(' -- Start of __consolidate_daily_payin')
        if is_run_mode_forecast:
            path_peak = self.daily_path_peak_without_actuals
            path_valley = self.daily_path_valley_without_actuals
            consolidated_path = self.consolidated_path_without_actuals
        else:
            path_peak = self.daily_path_peak_with_actuals
            path_valley = self.daily_path_valley_with_actuals
            consolidated_path = self.consolidated_path_with_actuals
        df_valley = self.__read_all_files_from_directory_to_df(path_valley)
        df_peak = self.__read_all_files_from_directory_to_df(path_peak)
        df = pd.concat([df_valley, df_peak])

        self.__prepare_and_save_daily_payin(df, consolidated_path)
        return df_valley, df_peak

    def __consolidate_monthly_payin(self, is_run_mode_forecast):
        if is_run_mode_forecast:
            path_peak = self.monthly_path_peak_without_actuals
            path_valley = self.monthly_path_valley_without_actuals
            consolidated_path = self.consolidated_path_without_actuals
        else:
            path_peak = self.monthly_path_peak_with_actuals
            path_valley = self.monthly_path_valley_with_actuals
            consolidated_path = self.consolidated_path_with_actuals

        logger.info(' -- Start of __consolidate_monthly_payin')
        df_valley = self.__read_all_files_from_directory_to_df(path_valley)
        df_peak = self.__read_all_files_from_directory_to_df(path_peak)
        df = pd.concat([df_valley, df_peak])
        df.to_csv(consolidated_path + f'{self.required_agg}_' + self.monthly_payin_file_name, index=False)

    def __prepare_and_save_daily_payout(self, df, consolidated_path):
        df['date_lag'] = df['date_lag'].astype(str)
        df.rename(
            columns={
                'date_lag': 'forecast_day',
                'rolling_sum_3d_forecast': 'three_day_forecast_usd',
                'forecast_lag': 'one_day_forecast_usd'
            },
            inplace=True
        )
        df['agg_type'] = self.required_agg
        df['one_day_actual_usd'] = df['sum_one_day_actual_usd'].fillna(0)
        df['one_day_forecast_usd'] = df['one_day_forecast_usd'].astype(int)
        df['three_day_forecast_usd'] = df['three_day_forecast_usd'].astype(int)
        df['ic_payout_forecast_id'] = df.apply(lambda row: '_'.join([
            str(row["agg_type"]),
            str(row["agg_column"]),
            str(row["forecast_day"])
        ]).lower(), axis=1)
        df = df[
            [
                'ic_payout_forecast_id', 'agg_type', 'agg_column', 'forecast_day',
                'one_day_forecast_usd', 'three_day_forecast_usd', 'one_day_actual_usd',
                'three_day_actual_usd'
            ]
        ]
        df.to_csv(consolidated_path + f'{self.required_agg}_' + self.daily_payout_file_name, index=False)

    def __prepare_and_save_daily_payin(self, df, consolidated_path):
        df.rename(columns={'date': 'forecast_day',
                           'forecast': 'forecast_usd',
                           'forecast_start_date': 'batch_forecast_start_date',
                           'forecast_end_date': 'batch_forecast_end_date'}, inplace=True)
        df['agg_type'] = self.required_agg
        df['forecast_usd'] = df['forecast_usd'].fillna(0).astype(int)
        df['ic_payin_forecast_id'] = df.apply(lambda row: '_'.join(
            [
                str(row["agg_type"]),
                str(row["agg_column"]),
                str(row["forecast_day"]),
                str(row["is_eom_peak_heuristic"]),
                str(row["payment_cycle_scale"]),
                str(row["contract_type"]),
                str(row["forecast_type"])
            ]).lower(), axis=1
        )
        df = df[
            [
                'ic_payin_forecast_id', 'agg_type', 'agg_column', 'forecast_day', 'is_eom_peak_heuristic',
                'payment_cycle_scale', 'contract_type', 'forecast_type', 'train_start_date', 'train_end_date',
                'batch_forecast_start_date', 'batch_forecast_end_date', 'forecast_usd', 'count_contract_due_next_day',
                'average_pay_in_previous_month', 'ratio_contracts_inactive', 'average_correction_ratio_previous_month'
            ]
        ]
        df.to_csv(consolidated_path + f'{self.required_agg}_' + self.daily_payin_file_name, index=False)

    def __read_all_files_from_directory_to_df(self, path):
        all_files = glob.glob(os.path.join(path, "*.csv"))
        all_files_current_agg = list(filter(lambda file_name: self.required_agg in file_name, all_files))
        df = pd.concat((pd.read_csv(f) for f in all_files_current_agg), ignore_index=True)
        return df

    def __compute_forecast_merged(self, line, df_number_days_eom_heuristic):
        if line['is_eom_peak_heuristic'] is True:
            number_days_eom_peak_heuristic = df_number_days_eom_heuristic[
                (df_number_days_eom_heuristic['agg_column'] == line['agg_column'])
                & (df_number_days_eom_heuristic['payment_cycle_scale'] == line['payment_cycle_scale'])
                & (df_number_days_eom_heuristic['contract_type'] == line['contract_type'])
                & (df_number_days_eom_heuristic['forecast_start_date'] == line['forecast_start_date'])][
                'count'].iloc[0]
            if number_days_eom_peak_heuristic == 1:
                correction_ratio = 1
            elif line['previous_day_is_eom_peak_heuristic'] is False:
                correction_ratio = 1 - self.peak_correction_ratio
            elif line['next_day_is_eom_peak_heuristic'] is False:
                correction_ratio = 1 + self.peak_correction_ratio
            else:
                correction_ratio = 1
            return (line['forecast_peak'] / number_days_eom_peak_heuristic) * correction_ratio
        else:
            return line['forecast_valley']

    def __compute_number_days_eom_heuristic(self, df_valley):
        logger.info(' -- Start of __compute_number_days_eom_heuristic')
        df_number_days_eom_heuristic = (
            df_valley[
                ['forecast_start_date', 'payment_cycle_scale', 'agg_column', 'contract_type', 'is_eom_peak_heuristic']
            ]
            .groupby(['forecast_start_date', 'payment_cycle_scale', 'agg_column', 'contract_type'], as_index=False)
            .value_counts()
            .drop_duplicates()
        )
        df_number_days_eom_heuristic = df_number_days_eom_heuristic[df_number_days_eom_heuristic['is_eom_peak_heuristic'] == True]  # noqa E501
        return df_number_days_eom_heuristic

    def __get_shifted_eom_heuristic(self, df_valley_and_peak, shift_value):
        return df_valley_and_peak.groupby(['payment_cycle_scale', 'agg_column', 'contract_type'],
                                          as_index=False)['is_eom_peak_heuristic'].shift(shift_value)

    def __merge_valley_and_peak(self, df_peak, df_valley, df_number_days_eom_heuristic):
        logger.info(' -- Start of __merge_valley_and_peak')
        df_peak_for_merge = df_peak[
            ['agg_column', 'payment_cycle_scale', 'contract_type', 'forecast_start_date', 'forecast']]
        df_valley_and_peak = df_valley.merge(df_peak_for_merge,
                                             on=['agg_column', 'payment_cycle_scale', 'contract_type',
                                                 'forecast_start_date'], suffixes=['_valley', '_peak'], how='left')
        df_valley_and_peak.sort_values(by='date', inplace=True)

        df_valley_and_peak['previous_day_is_eom_peak_heuristic'] = self.__get_shifted_eom_heuristic(
            df_valley_and_peak,
            1
        )
        df_valley_and_peak['next_day_is_eom_peak_heuristic'] = self.__get_shifted_eom_heuristic(df_valley_and_peak, -1)
        df_valley_and_peak['forecast_merged'] = df_valley_and_peak.apply(
            lambda line: self.__compute_forecast_merged(line, df_number_days_eom_heuristic), axis=1
        )
        return df_valley_and_peak

    def __group_per_day(self, df_valley_and_peak):
        df_daily_grouped = df_valley_and_peak[['agg_column', 'date', 'forecast_merged']] \
            .groupby(['agg_column', 'date'], as_index=False) \
            .sum()
        df_daily_grouped['date'] = pd.to_datetime(df_daily_grouped['date'])
        df_daily_grouped['weekday'] = df_daily_grouped['date'].apply(lambda x: (x + timedelta(days=1))).dt.weekday
        return df_daily_grouped

    def __compute_lagged_forecast(self, df_daily_grouped, df_payin_to_payout_density_function):
        logger.info(' -- Start of __compute_lagged_forecast')
        # Compute laged forecast
        df_daily_with_density_function = df_daily_grouped.merge(df_payin_to_payout_density_function,
                                                                left_on=['agg_column', 'weekday'],
                                                                right_on=[self.agg_column,
                                                                          'pay_in_week_day'])
        df_daily_with_density_function['date_lag'] = df_daily_with_density_function['date'] + pd.to_timedelta(
            df_daily_with_density_function['diff_day_payin_to_payout'].astype(str) + "day")
        df_daily_with_density_function['forecast_lag'] = (
            df_daily_with_density_function['forecast_merged'] * df_daily_with_density_function['pct_payout_per_day']
        )
        df_forecast_lag = df_daily_with_density_function[['agg_column', 'date_lag', 'forecast_lag']] \
            .groupby(['agg_column', 'date_lag'], as_index=False) \
            .sum()

        return df_forecast_lag

    def __load_pay_in_to_pay_out(self):
        logger.info(' -- Start of __load_pay_in_to_pay_out')
        if self.required_agg == 'financial_account':
            df_payin_to_payout_density_function = (
                self.snowflake_client.query(PAYIN_TO_PAYOUT_QUERY_AGG_FINANCIAL_ACCOUNT))
        else:
            df_payin_to_payout_density_function = (
                self.snowflake_client.query(PAYIN_TO_PAYOUT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY))
        return df_payin_to_payout_density_function

    def __compute_rolling_sum_following_days(self, df_lag, date_col_name, measure_col_name, output_col_name):
        df_lag[output_col_name] = df_lag[['agg_column', date_col_name, measure_col_name]][::-1] \
                                            .groupby('agg_column')[measure_col_name] \
                                            .rolling(window=3, min_periods=0) \
                                            .sum() \
                                            .reset_index(level=0, drop=True)

        return df_lag

    def __consolidate_payin_to_payout(self, df_valley, df_peak, df_payout, is_run_mode_forecast):
        logger.info(' -- Start of consolidate_payin_to_payout')
        if is_run_mode_forecast:
            consolidated_path = self.consolidated_path_without_actuals
        else:
            consolidated_path = self.consolidated_path_with_actuals

        df_payin_to_payout_density_function = self.__load_pay_in_to_pay_out()
        df_number_days_eom_heuristic = self.__compute_number_days_eom_heuristic(df_valley)
        df_valley_and_peak = self.__merge_valley_and_peak(df_peak, df_valley, df_number_days_eom_heuristic)
        df_daily_grouped = self.__group_per_day(df_valley_and_peak)
        df_forecast_lag = self.__compute_lagged_forecast(df_daily_grouped, df_payin_to_payout_density_function)
        df_forecast_lag = df_forecast_lag.merge(
            df_payout,
            left_on=['agg_column', 'date_lag'],
            right_on=['agg_column', 'payout_date'],
            how='left'
        )
        df_forecast_lag = self.__compute_rolling_sum_following_days(
            df_forecast_lag,
            'date_lag',
            'forecast_lag',
            'rolling_sum_3d_forecast'
        )
        df_forecast_lag = self.__compute_rolling_sum_following_days(
            df_forecast_lag,
            'payout_date',
            'sum_one_day_actual_usd',
            'three_day_actual_usd'
        )
        self.__prepare_and_save_daily_payout(df_forecast_lag, consolidated_path)
        return df_forecast_lag

    def __compute_errors(self, df_forecast_lag):
        logger.info(' -- Start of __compute_errors')

        df_actual_payout = self.__load_actual_payout()
        df_daily_balance = self.__load_daily_balance()
        df_daily_balance = self.__filter_agg_column(df_daily_balance, df_forecast_lag)

        df_error_monthly_one_day = self.__compute_one_day_forecast_error(df_forecast_lag, df_actual_payout)
        df_error_monthly_three_day = self.__compute_three_day_forecast_error(df_forecast_lag, df_actual_payout)

        df_error_monthly_one_day.to_csv(
            self.consolidated_path + f'{self.required_agg}_' + self.monthly_payout_one_day_error_file_name,
            index=False
        )
        df_error_monthly_three_day.to_csv(
            self.consolidated_path + f'{self.required_agg}_' + self.monthly_payout_three_day_error_file_name,
            index=False
        )

    def __compute_one_day_forecast_error(self, df_forecast_lag, df_actual_payout):
        df_error = df_forecast_lag.merge(df_actual_payout, left_on=['agg_column', 'date_lag'],
                                         right_on=['agg_column', 'payout_date'])
        df_error['error'] = df_error['forecast_lag'] - df_error['total_withdrawal_amount']
        df_error['absolute_error'] = abs(df_error['error'])
        df_error['absolute_percentual_error'] = df_error['absolute_error'] / df_error['total_withdrawal_amount']
        df_error['percentual_error'] = df_error['error'] / df_error['total_withdrawal_amount']

        df_error_monthly = df_error[
            ['agg_column', 'payout_month', 'error', 'absolute_error', 'absolute_percentual_error',
             'total_withdrawal_amount', 'forecast_lag', 'percentual_error']] \
            .groupby(['agg_column', 'payout_month'], as_index=False) \
            .agg({'absolute_error': 'mean',
                  'absolute_percentual_error': 'mean',
                  'total_withdrawal_amount': ['mean', 'sum'],
                  'forecast_lag': 'sum',
                  'percentual_error': ['min', p05, p10],
                  'error': ['min', p05, p10],
                  })
        df_error_monthly.columns = ['_'.join(col) if len(col[1]) > 0 else col[0] for col in df_error_monthly.columns]
        df_error_monthly.rename(columns={'absolute_error_mean': 'mean_absolute_error',
                                         'absolute_percentual_error_mean': 'mean_absolute_percentual_error',
                                         'total_withdrawal_amount_mean': 'mean_payout',
                                         'total_withdrawal_amount_sum': 'total_payout',
                                         'forecast_lag_sum': 'total_forecast'},
                                inplace=True
                                )
        df_error_monthly['monthly_percentual_error'] = (
            (df_error_monthly['total_forecast'] - df_error_monthly['total_payout']) / df_error_monthly['total_payout']
        )
        df_error_monthly = df_error_monthly[[
            'agg_column',
            'payout_month',
            'mean_absolute_error',
            'mean_payout',
            'total_payout',
            'total_forecast',
            'mean_absolute_percentual_error',
            'monthly_percentual_error',
            'percentual_error_min',
            'percentual_error_p05',
            'percentual_error_p10',
            'error_min',
            'error_p05',
            'error_p10'
        ]]
        return df_error_monthly

    # TODO - Compute the 3 Days Window forecast before in the script to have it in the payout file.
    def __compute_three_day_forecast_error(self, df_forecast_lag, df_actual_payout):
        # MVP - 3 Days Error
        def compute_rolling_sum_following_days(df_error):
            df_error['rolling_sum_3d_forecast'] = (
                df_error[['agg_column', 'date_lag', 'forecast_lag']][::-1]
                .groupby('agg_column')['forecast_lag']
                .rolling(window=3)
                .sum()
                .reset_index(level=0, drop=True)
            )

            df_error['rolling_sum_3d_actuals'] = (
                df_error[['agg_column', 'date_lag', 'total_withdrawal_amount']][::-1]
                .groupby('agg_column')['total_withdrawal_amount']
                .rolling(window=3)
                .sum()
                .reset_index(level=0, drop=True)
            )

            return df_error
        df_error = df_forecast_lag.merge(df_actual_payout, left_on=['agg_column', 'date_lag'],
                                         right_on=['agg_column', 'payout_date'])
        df_error = compute_rolling_sum_following_days(df_error)
        df_error['error'] = df_error['rolling_sum_3d_forecast'] - df_error['rolling_sum_3d_actuals']
        df_error['absolute_error'] = abs(df_error['error'])
        df_error['absolute_percentual_error'] = df_error['absolute_error'] / df_error['rolling_sum_3d_actuals']
        df_error['percentual_error'] = df_error['error'] / df_error['rolling_sum_3d_actuals']

        df_error_monthly = df_error[
            ['agg_column', 'payout_month', 'error', 'absolute_error', 'absolute_percentual_error',
             'rolling_sum_3d_actuals', 'rolling_sum_3d_forecast', 'percentual_error']] \
            .groupby(['agg_column', 'payout_month'], as_index=False) \
            .agg({'absolute_error': 'mean',
                  'absolute_percentual_error': 'mean',
                  'rolling_sum_3d_actuals': ['mean', 'sum'],
                  'rolling_sum_3d_forecast': 'sum',
                  'percentual_error': ['min', p05, p10],
                  'error': ['min', p05, p10],
                  })
        df_error_monthly.columns = ['_'.join(col) if len(col[1]) > 0 else col[0] for col in df_error_monthly.columns]
        df_error_monthly.rename(columns={'absolute_error_mean': 'mean_absolute_error',
                                         'absolute_percentual_error_mean': 'mean_absolute_percentual_error',
                                         'rolling_sum_3d_actuals_mean': 'mean_payout',
                                         'rolling_sum_3d_actuals_sum': 'total_payout',
                                         'rolling_sum_3d_forecast_sum': 'total_forecast'},
                                inplace=True
                                )
        df_error_monthly['monthly_percentual_error'] = (df_error_monthly['total_forecast'] - df_error_monthly[
            'total_payout']) / df_error_monthly['total_payout']
        df_error_monthly = df_error_monthly[[
            'agg_column',
            'payout_month',
            'mean_absolute_error',
            'mean_payout',
            'total_payout',
            'total_forecast',
            'mean_absolute_percentual_error',
            'monthly_percentual_error',
            'percentual_error_min',
            'percentual_error_p05',
            'percentual_error_p10',
            'error_min',
            'error_p05',
            'error_p10'
        ]]

        return df_error_monthly

    def __load_actual_payout(self):
        if self.required_agg == 'financial_account':
            df_payout = self.snowflake_client.query(PAY_OUT_QUERY_AGG_FINANCIAL_ACCOUNT)
        else:
            df_payout = self.snowflake_client.query(PAY_OUT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY)

        df_payout['payout_date'] = pd.to_datetime(df_payout['payout_date'])

        return df_payout

    def __load_daily_balance(self):
        df_daily_balance = pd.read_csv('data/daily_balance.csv')
        df_daily_balance.columns = df_daily_balance.columns.str.lower()
        df_daily_balance['balance_date'] = pd.to_datetime(df_daily_balance['balance_date'])

        return df_daily_balance

    def __filter_agg_column(self, df_daily_balance, df_forecast_lag):
        list_agg_column = df_forecast_lag['agg_column'].unique().tolist()
        return df_daily_balance[df_daily_balance['agg_column'].isin(list_agg_column)]

    def __save_local_to_snowflake(self, table_name, file_name, list_exec_params, consolidated_path):

        list_df = []
        for exec_params in list_exec_params:
            logger.info('Read file ' + consolidated_path + f'{exec_params["required_agg"]}_' + file_name)
            df_current = pd.read_csv(consolidated_path + f'{exec_params["required_agg"]}_' + file_name)
            df_current['agg_column'] = df_current['agg_column'].astype(str)
            list_df.append(df_current)

        df = pd.concat(list_df, ignore_index=True)
        self.snowflake_client.write(
            df,
            table_name=table_name,
            schema=self.output_schema,
            database=self.output_db,
            overwrite=True
        )

    def save_forecast_to_snowflake(self, list_exec_params, is_run_mode_forecast):
        if is_run_mode_forecast:
            consolidated_path = self.consolidated_path_without_actuals
        else:
            consolidated_path = self.consolidated_path_with_actuals
        if self.is_save_to_snowflake is True:
            logger.info('Saving forecast to snowflake - is_save_to_snowflake == True')
            self.__save_local_to_snowflake(self.output_table_daily_payin,
                                           self.daily_payin_file_name,
                                           list_exec_params,
                                           consolidated_path)
            self.__save_local_to_snowflake(self.output_table_daily_payout,
                                           self.daily_payout_file_name,
                                           list_exec_params,
                                           consolidated_path)
        else:
            logger.info('Not saving forecast to snowflake - is_save_to_snowflake == False')
