from ml.contractors_withdrawal_forecast.config import (
    INPUT_DB,
    INPUT_SCHEMA
)

PAY_IN_QUERY_AGG_FINANCIAL_ACCOUNT = f"""
    SELECT * FROM {INPUT_DB}.{INPUT_SCHEMA}.ic_forecast_model_input_payin_agg_financial_account;
"""
PAY_IN_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY = f"""
    SELECT * FROM {INPUT_DB}.{INPUT_SCHEMA}.ic_forecast_model_input_payin_agg_payment_method_and_currency
"""

PAY_OUT_QUERY_AGG_FINANCIAL_ACCOUNT = f"""
    SELECT * FROM {INPUT_DB}.{INPUT_SCHEMA}.ic_forecast_model_input_payout_actual_agg_financial_account;
"""
PAY_OUT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY = f"""
    SELECT * FROM {INPUT_DB}.{INPUT_SCHEMA}.ic_forecast_model_input_payout_actual_agg_payment_method_and_currency;
"""

DUE_PAYMENT_QUERY_AGG_FINANCIAL_ACCOUNT = f"""
    SELECT * FROM {INPUT_DB}.{INPUT_SCHEMA}.ic_forecast_model_input_due_payment_agg_financial_account
"""
DUE_PAYMENT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY = f"""
    SELECT * FROM {INPUT_DB}.{INPUT_SCHEMA}.ic_forecast_model_input_due_payment_agg_payment_method_and_currency
"""

PAYIN_TO_PAYOUT_QUERY_AGG_FINANCIAL_ACCOUNT = f"""
    SELECT * FROM {INPUT_DB}.{INPUT_SCHEMA}.ic_forecast_model_input_payin_to_payout_agg_financial_account;
"""
PAYIN_TO_PAYOUT_QUERY_AGG_PAYMENT_METHOD_AND_CURRENCY = f"""
    SELECT * FROM {INPUT_DB}.{INPUT_SCHEMA}.ic_forecast_model_input_payin_to_payout_agg_payment_method_and_currency;
"""
