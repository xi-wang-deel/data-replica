-- stg_slack_deel__users.sql

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        id as slack_user_id,
        team_id as slack_team_id,

        -- Strings
        profile_title as job_title,
        profile_status_text,
        profile_last_name,
        profile_first_name,
        profile_display_name,
        name as slack_user_name,
        time_zone,
        time_zone_label,
        locale,
        profile_email,


        -- Numerics
        time_zone_offset / 3600.0 as utc_offset_hours,


        -- Booleans
        is_admin,
        is_bot,
        deleted as is_deactivated,



        -- Dates
        profile_start_date as employee_start_date,

        -- Timestamps
        to_timestamp(updated) as updated_at,

        -- JSON
        profile_fields

    from
        {{ source('slack', 'users') }}

    where _fivetran_deleted = false
)

select *
from final
