-- dim_background_check_accounts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product', 'tags']
) }}

with final as (
    select
        background_check_account_id,
        organization_id,
        creator_id,
        external_id,
        status,
        provider,
        should_store_results,
        created_at,
        updated_at
    from {{ ref('stg_deel_verifications__background_check_accounts') }}
)

select *
from final
