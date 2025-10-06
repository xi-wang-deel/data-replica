-- dim_signup_and_onboarding_entities.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'legal_entity_id',
    tags = ['hourly', 'product', 'onboarding']
) }}

with final as (
    select *
    from {{ ref('int_entity_onboarding_pivoted') }}
)

select * from final
