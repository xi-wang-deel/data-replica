-- dim_background_check_accounts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product', 'tags']
) }}

with final as (
    select
        background_check_account_id,
        organization_id,
        creator_id,
        reason,
        status,
        provider_status,
        created_at,
        updated_at,
        deleted_at
    from {{ ref('stg_deel_public__background_check_accounts') }}
)

select *
from final
