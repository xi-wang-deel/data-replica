-- dim_calcom_users.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    unique_key = 'calcom_user_id',
    tags = ['daily']
  )
}}

with deel_user_org_details as (
    select *
    from {{ ref('int_deel_hr_deel_org_chart') }}
    qualify row_number() over (partition by deel_work_email order by engage_org_profile_id) = 1
),

final as (
    select
        -- IDs
        u.calcom_user_id,

        -- Strings
        u.username,
        u.email,
        u.bio,
        u.user_timezone,
        org.department as user_department,
        org.manager_deel_work_email as user_direct_manager_email,
        org.manager_name as user_direct_manager_name,

        -- Dates
        u.user_created_date

    from {{ ref('stg_api_calcom_deel__users') }} as u
        left join deel_user_org_details as org
            on u.email = org.deel_work_email
)

select *
from final
