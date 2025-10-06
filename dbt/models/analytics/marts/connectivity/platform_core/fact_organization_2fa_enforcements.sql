-- fact_organization_2fa_enforcements.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['daily']
) }}

with final as (

    select
        unique_key,
        role_setting_id,
        role_id,
        organization_id,

        role_name,
        role_scope,

        is_2fa_enforced,
        role_setting_created_at,
        role_setting_updated_at

    from {{ ref('int_2fa_enforcements') }}
    where is_most_recent_version = true

)

select *
from final
