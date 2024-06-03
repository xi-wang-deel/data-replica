-- dim_wiki_users.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'user_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        u.user_id,

        -- Strings
        u.user_name,
        u.user_email,
        org.department as user_department,
        org.manager_deel_work_email as user_direct_manager_email,
        org.manager_name as user_direct_manager_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        u.user_created_at,
        u.user_updated_at,
        u.user_last_login_at



        -- Semi-structured data

    from {{ ref('stg_deel_wiki__users') }} as u
        left join {{ ref('int_deel_engage_deel_org_chart') }} as org
            on u.user_email = org.deel_work_email
)

select *
from final
