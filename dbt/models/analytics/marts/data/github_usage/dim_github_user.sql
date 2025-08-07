--dim_github_user.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with github_users as (
    select *
    from {{ ref('int_github_user') }}
),

github_users_team_mapping as (
    select *
    from {{ ref('stg_google_sheets_deel__github_team_mapping') }}
),

dim_deelers_categorization as (
    select *
    from {{ ref('dim_deelers_categorization') }}
),

final as (
    select
        -- IDs
        u.user_id,
        -- Strings
        u.user_login,
        u.user_type,
        u.user_name,
        u.user_email,
        t.user_team,
        d.department as user_department,
        d.job_title as user_job_title,
        -- Booleans
        d.is_worker_active as is_worker_active,
        -- Timestamps
        u.user_created_at,
        u.user_updated_at
    from
        github_users as u
        left join dim_deelers_categorization as d
            on u.user_email = d.work_email
        left join github_users_team_mapping as t
            on u.user_email = t.user_email
)

select *
from final
