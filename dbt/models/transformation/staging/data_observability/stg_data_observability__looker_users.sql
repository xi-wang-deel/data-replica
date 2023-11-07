-- stg_data_observability__looker_users.sql

{{
  config(
    materialized = 'view',
    schema = 'data_observability',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as user_id,

        -- Strings
        first_name,
        last_name,
        email,
        job_title,
        department,
        team,
        subteam,
        last_login_method,
        current_session_login_method,

        -- Booleans
        is_disabled,
        is_mgmt,
        iff(first_name = 'Embed' and last_name = 'User', true, false) as is_embedded_user,
        has_api_credentials,
        presumed_looker_employee as is_presumed_looker_employee,
        verified_looker_employee as is_verified_looker_employee,

        -- Dates
        last_login_date::date as last_login_date,

        -- Timestamps
        current_session_created_at,
        current_session_expires_at,
        last_updated as last_updated_at,

        -- Semi-structured
        strtok_to_array(trim(trim(replace(trim(role_ids), '''', ''), '"[]')), ' ,') as role_ids,
        strtok_to_array(trim(trim(replace(trim(group_ids), '''', ''), '"[]')), ' ,') as group_ids

    from {{ source('data_observability', 'looker_users') }}
)

select *
from final
