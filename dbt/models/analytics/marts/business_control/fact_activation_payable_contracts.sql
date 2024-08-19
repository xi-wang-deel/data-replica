-- fact_activation_payable_contracts.sql

{{
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['daily', 'business_control'],
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month','contract_id']) }}
            as payable_activation_key,
        reporting_month,
        contract_id,
        is_payable,
        is_payable_activated,
        is_payable_deactivated
    from {{ ref('int_contract_payable_monthly') }}
)

select * from final
