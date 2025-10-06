-- fact_organization_whitelabel_monthly.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with final as (

    select
        unique_key,
        reporting_month,
        organization_id,
        whitelabel_setting_id,
        organization_name,
        first_active_month,
        last_active_month,
        whitelabel_enabled_at,
        whitelabel_disabled_at
    from {{ ref('int_organization_whitelabel_monthly') }}

)

select *
from final
