-- rpt_nav_users.sql
-- TODO: delete model after new NavBar release EoQ2 2024

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_platform',
    tags = ['daily']
) }}

with top_nav_users as (
    select distinct user_id
    from {{ ref('top_nav_users_20240313') }}
),

final as (
    select
        dim_users.*,
        iff(top_nav_users.user_id is null, false, true) as was_user_used_in_survey
    from {{ ref('dim_user') }} as dim_users
        left join top_nav_users
            on dim_users.user_id = top_nav_users.user_id
)

select * from final
