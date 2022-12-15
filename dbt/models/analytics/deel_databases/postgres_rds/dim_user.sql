{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with users_with_employee_and_contractor_profiles as (
select
    user_id,
    profile_id,
    is_employee
from {{ ref('base_profile') }}
where profile_type = 'contractor'
and is_employee in (false, true)  -- don't need this line if there's no nulls
and archived_at is null
qualify count(distinct is_employee) over (partition by user_id) > 1
order by 1,2
),

user_with_both_profiles as (
select distinct
    user_id,
    true as user_has_employee_and_contractor_profile
from users_with_employee_and_contractor_profiles
)

select
    u.user_id,
    u.normalized_email as email,
    u.signup_route,
    u.source,
    u.other_source_input,
    u.created_at,
    u.updated_at,
    u.verified_at,
    u.logged_out_at,
    u.resetted_at,
    bp.user_has_employee_and_contractor_profile
from {{ active_snapshot('user_snapshot') }} u
left join user_with_both_profiles bp on bp.user_id = u.user_id
