-- dim_signup_and_onboarding_contracts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'contract_oid',
    tags = ['hourly', 'product', 'onboarding']
) }}

with final as (
    select *
    from {{ ref('int_contract_onboarding_pivoted') }}
)

select * from final
