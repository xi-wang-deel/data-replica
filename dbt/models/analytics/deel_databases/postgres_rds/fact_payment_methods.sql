-- fact_payment_methods.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        method_id,
        profile_id,
        organization_id,
        verify_attempts,
        payment_method,
        is_active,
        is_default,
        is_cross_border,
        payload,
        verification_status,
        refreshed_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__payment_methods') }}
)

select *
from final
