-- fact_partner_portal_users_activity

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        unique_key,
        organization_id,
        profile_id,
        event_uuid,
        role,
        department,
        job_title,
        is_active,
        page_path,
        page_url,
        partner_portal_enabled_at,
        event_at
    from {{ ref('int_partner_portal_users_activity') }}

)

select *
from final
