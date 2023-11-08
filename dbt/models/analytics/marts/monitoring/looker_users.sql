-- looker_users.sql

{{ config(
    materialized = 'table',
    schema = 'admin',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

----------------------
-- importing CTEs

with looker_users as (
    select *
    from {{ ref('stg_data_observability__looker_users') }}
),

looker_roles as (
    select *
    from {{ ref('stg_data_observability__looker_roles') }}
),

----------------------
-- Transformations

looker_user_role as ( --create a record per user/role combination
    select
        u.user_id,
        r.value::int as role_id
    from
        looker_users as u,
        lateral flatten(input => role_ids) as r
),

looker_user_role_price as ( -- bring in pricing info per role and qualify for ONLY the highest priced role per user
    select
        ur.user_id,
        ur.role_id,
        r.role_name as highest_value_role_name,
        r.role_price as highest_value_role_price
    from looker_user_role as ur
        left join looker_roles as r
            on ur.role_id = r.role_id
    qualify row_number() over (partition by ur.user_id order by r.role_price desc nulls last) = 1
),

final as ( -- join user data with the highest priced role info
    select
        -- IDs
        u.user_id,

        -- Strings
        u.first_name,
        u.last_name,
        u.email,
        u.job_title,
        u.department,
        u.team,
        u.subteam,
        u.last_login_method,
        u.current_session_login_method,
        urp.highest_value_role_name,

        -- Numbers
        iff(u.is_embedded_user = true, 37.48, urp.highest_value_role_price) as highest_value_role_price,

        -- Booleans
        u.is_embedded_user,
        u.is_disabled,
        u.is_mgmt,
        u.has_api_credentials,
        u.is_presumed_looker_employee,
        u.is_verified_looker_employee,

        -- Dates
        u.last_login_date,

        -- Timestamps
        u.current_session_created_at,
        u.current_session_expires_at,
        u.last_updated_at,

        -- Semi-structured
        u.role_ids,
        u.group_ids

    from looker_users as u
        left join looker_user_role_price as urp
            on u.user_id = urp.user_id
)

select *
from final
