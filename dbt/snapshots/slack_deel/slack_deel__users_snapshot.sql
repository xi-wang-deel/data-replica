-- slack_deel__users_snapshot.sql

{% snapshot slack_deel__users_snapshot %}

{{ config(
    tags = ['slack_snapshot', 'slack_deel'],
    target_schema = 'slack_deel',
    unique_key = 'slack_user_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = True,
) }}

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
    time_zone_offset,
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

{% endsnapshot %}
