--fact_activation_payable_contracts.sql
{{
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with final as (
    select
        payable_activation_key,
        date_month,
        contract_id,
        is_payable,
        is_payable_activated,
        is_payable_deactivated
    from {{ ref('int_activation_payable_contracts') }}
)

select * from final
