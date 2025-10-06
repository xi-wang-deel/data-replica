from datetime import datetime

import pandas as pd
import numpy as np
from dateutil.relativedelta import relativedelta

from ml.contractors_withdrawal_forecast.config_construct import (
    ConfigConstruct
)
from ml.contractors_withdrawal_forecast.queries import (
    PAY_IN_QUERY_AGG_FINANCIAL_ACCOUNT,
    PAY_IN_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY,
    PAY_IN_QUERY_AGG_PAYOUT_CURRENCY,
    PAY_IN_QUERY_AGG_PAYIN_CURRENCY
)

from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger


class DataOperationsPayin(ConfigConstruct):
    # Function loading and preparing the pay-in data.
    # Return a Data Frame
    def __init__(self, snowflake_credentials: dict):
        super().__init__(snowflake_credentials)

        self.logger = get_logger()

    def set_exec_params(self, exec_param: dict):
        self.required_agg = exec_param['required_agg']
        self.agg_column = exec_param['agg_column']
        self.agg_column_force_run = exec_param['agg_column_force_run']

    def load_and_prepare_pay_in(self) -> pd.DataFrame:
        self.logger.info(' -- Start of load_and_prepare_pay_in')
        if self.required_agg == 'financial_account':
            df_payin = self.snowflake_client.query(PAY_IN_QUERY_AGG_FINANCIAL_ACCOUNT)
        elif self.required_agg == 'payment_method_and_currency':
            df_payin = self.snowflake_client.query(PAY_IN_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY)
        elif self.required_agg == 'payout_currency':
            df_payin = self.snowflake_client.query(PAY_IN_QUERY_AGG_PAYOUT_CURRENCY)
        elif self.required_agg == 'payin_currency':
            df_payin = self.snowflake_client.query(PAY_IN_QUERY_AGG_PAYIN_CURRENCY)
        else:
            raise NotImplementedError('The requested aggregation is not implemented')

        df_payin.columns = df_payin.columns.str.lower()
        df_payin['created_date'] = pd.to_datetime(df_payin['created_date'])
        df_payin['created_day'] = df_payin['created_date'].dt.floor('d')
        df_payin['created_week'] = df_payin['created_date'].dt.floor('7D')
        df_payin['created_3day'] = df_payin['created_date'].dt.floor('3D')
        df_payin['payment_cycle_scale'] = df_payin['payment_cycle_scale'].replace(np.nan, 'not_available')
        df_payin['contract_type_group'] = df_payin['contract_type_group'].replace(np.nan, 'not_available')

        if self.agg_column not in df_payin.columns:
            raise f'Error - Missing the agg column in the pay-in data ({self.agg_column} expected).'
        if self.required_agg == 'financial_account':
            df_payin[self.agg_column] = df_payin[self.agg_column].astype(int, errors='ignore')
        return df_payin

    def __generate_previous_month_tuple(self):
        first_day_of_month = datetime.today().replace(day=1)
        start = first_day_of_month - relativedelta(months=1)
        end = first_day_of_month
        return start.strftime('%Y-%m-%d'), end.strftime('%Y-%m-%d')

    def __get_top_current_agg_column(self, df, n_top):
        previous_month_tuple = self.__generate_previous_month_tuple()
        df_last_month = df[(df['created_day'] >= previous_month_tuple[0]) & (
                    df['created_day'] <= previous_month_tuple[1])]
        return df_last_month[[self.agg_column, self.target_column]] \
            .groupby(self.agg_column, as_index=False) \
            .sum() \
            .sort_values(by=self.target_column, ascending=False) \
            .head(n_top)[self.agg_column] \
            .apply(lambda val: int(val) if self.required_agg == 'financial_account' else val) \
            .to_list()

    def __get_list_agg(self, df_payin, n_top):
        self.logger.info(' -- Start of get_list_agg_iter')
        list_agg_iter = self.__get_top_current_agg_column(df_payin, n_top=n_top)

        return list_agg_iter

    def __get_list_payment_cycle_scale(self, df_payin):
        self.logger.info(' -- Start of get_list_payment_cycle_scale')
        return list(dict.fromkeys(df_payin['payment_cycle_scale'].to_list()))

    def __get_list_contract_type(self, df_payin):
        self.logger.info(' -- Start of get_list_contract_types')
        return list(dict.fromkeys(df_payin['contract_type_group'].to_list()))

    def get_iter_list(self, df_payin, n_top):
        self.logger.info(' -- Start of get_iter_list')
        list_agg = self.__get_list_agg(df_payin, n_top)
        list_payment_cycle_scale = self.__get_list_payment_cycle_scale(df_payin)
        list_contract_type = self.__get_list_contract_type(df_payin)

        return list_agg, list_payment_cycle_scale, list_contract_type

    def filter_inactive_agg(self, df_payin_grouped, agg_iter):
        self.logger.info(' -- Start of filter_inactive_agg')
        if self.required_agg == 'financial_account':
            if agg_iter == 2319:
                return df_payin_grouped[df_payin_grouped['created_day'] >= '2023-11-01']
            if agg_iter == 7989:
                return df_payin_grouped[df_payin_grouped['created_day'] >= '2024-04-01']
            else:
                return df_payin_grouped
        else:
            return df_payin_grouped

    def group_payin(self, df_payin):
        self.logger.info(' -- Start of group_payin')
        df_payin_grouped = (
            df_payin[[self.agg_column, 'payment_cycle_scale', 'contract_type_group', 'created_day', 'count_contract_id', self.target_column]]  # noqa E501
            .groupby([self.agg_column, 'payment_cycle_scale', 'contract_type_group', 'created_day'], as_index=False)
            .agg({self.target_column: 'sum', 'count_contract_id': 'count'})
        )
        df_payin_grouped['created_day'] = df_payin_grouped['created_day'].dt.tz_localize(None)
        return df_payin_grouped

    def filter_current_iter(self, df_payin_filter_grouped, agg_iter, payment_cycle_scale, contract_type):
        self.logger.info(' -- Start of filter_current_iter')
        return df_payin_filter_grouped[
            (df_payin_filter_grouped['payment_cycle_scale'] == payment_cycle_scale)
            & (df_payin_filter_grouped['contract_type_group'] == contract_type)
            & (df_payin_filter_grouped[self.agg_column] == agg_iter)
        ]

    def is_iter_with_records(self, df_payin_current, date_forecast_lower_bound, date_forecast_upper_bound):
        self.logger.info(' -- Start of is_iter_with_records')
        df_current_grouped_in_dates = df_payin_current[
            (df_payin_current['created_day'] >= date_forecast_lower_bound) & (df_payin_current['created_day'] < date_forecast_upper_bound)  # noqa E501
        ]
        if len(df_current_grouped_in_dates.index) > 1:
            return True
