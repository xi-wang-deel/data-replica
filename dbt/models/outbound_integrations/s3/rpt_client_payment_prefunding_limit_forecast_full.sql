-- rpt_client_payment_prefunding_limit_forecast_full.sql
{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_payroll_forecast']
) }}

with limit_data as (
    select
        org_id,
        forecasted_month,
        sum_gross_pay_next_month_predict_usd
    from {{ ref('rpt_client_payment_prefunding_limit_forecast') }}
    where forecasted_month = date_trunc('month', dateadd('day', 1, last_day(current_date())))
)

select object_construct(*)
from limit_data
