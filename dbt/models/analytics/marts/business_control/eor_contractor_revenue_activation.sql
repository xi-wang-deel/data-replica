--eor_contractor_revenue_activation
{{
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with final as (
    select
        month,
        revenue_classification,
        contract_id,
        total_revenue_usd,
        activation_flag
    from {{ ref('fact_eor_contractor_revenue_activation') }}
)

select *
from final --noqa:
