import pandas as pd
import numpy as np

from ml.contractors_withdrawal_forecast.queries import (
    DUE_PAYMENT_QUERY_AGG_FINANCIAL_ACCOUNT,
    DUE_PAYMENT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY,
    DUE_PAYMENT_QUERY_AGG_PAYOUT_CURRENCY,
    DUE_PAYMENT_QUERY_AGG_PAYIN_CURRENCY
)
from ml.contractors_withdrawal_forecast.config_construct import ConfigConstruct

from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger


class DataOperationsDuePayment(ConfigConstruct):

    def __init__(self, snowflake_credentials: dict):
        super().__init__(snowflake_credentials)

        self.logger = get_logger()

    def set_exec_params(self, exec_param: dict):
        self.required_agg = exec_param['required_agg']
        self.agg_column = exec_param['agg_column']
        self.agg_column_force_run = exec_param['agg_column_force_run']

    def load_and_prepare_due_payment(self):
        self.logger.info(' -- Start of load_and_prepare_due_payment')
        if self.required_agg == 'financial_account':
            df_due_payment = self.snowflake_client.query(DUE_PAYMENT_QUERY_AGG_FINANCIAL_ACCOUNT)
        elif self.required_agg == 'payment_method_and_currency':
            df_due_payment = self.snowflake_client.query(DUE_PAYMENT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY)
        elif self.required_agg == 'payout_currency':
            df_due_payment = self.snowflake_client.query(DUE_PAYMENT_QUERY_AGG_PAYOUT_CURRENCY)
        elif self.required_agg == 'payin_currency':
            df_due_payment = self.snowflake_client.query(DUE_PAYMENT_QUERY_AGG_PAYIN_CURRENCY)
        else:
            raise NotImplementedError('The requested aggregation is not implemented')

        df_due_payment.columns = df_due_payment.columns.str.lower()

        df_due_payment['created_day'] = (
            pd.to_datetime(df_due_payment['due_payment_reference_date']).dt.tz_localize(None)
        )

        if self.required_agg == 'financial_account':
            df_due_payment[self.agg_column] = df_due_payment[self.agg_column].replace(np.nan, 'not_available')

        return df_due_payment

    def filter_current_iter(self, df_due_payment, agg_iter, payment_cycle_scale, contract_type):
        self.logger.info(' -- Start of filter_current_iter')
        return df_due_payment[
            (df_due_payment['payment_cycle_scale'] == payment_cycle_scale)
            & (df_due_payment['contract_type_group'] == contract_type)
            & (df_due_payment[self.agg_column] == str(agg_iter))
        ]
