--stg_playvox_deel__users.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'distinct_key_column',
    enabled = false
) }}

select
    --Primary Key
    distinct_key_column,

    -- IDs
    user_id,
    ent_id,
    site_id,
    saml_id,
    google_id,

    -- Strings
    created_by,
    username,
    name,
    last_name,
    full_name,
    email,
    type,
    status,
    lang,
    assigned_last_date_reward,
    last_notifications_view,
    current_ui,
    auth_hash,
    platform,

    -- Numerics
    tz,
    times_assigned_reward,
    total_invitations_sent,

    -- Booleans
    is_light,
    is_founder,
    is_invisible,
    is_onboarding_completed,
    change_password,

    -- Dates

    -- Timestamps
    first_login_date,
    last_login_date,
    last_password_change,
    created_at_readable,
    updated_at_readable,
    created_at,
    updated_at,
    db_updated_at,

    -- Semi-structured data
    avatar,
    roles,
    integrations,
    profile,
    external_profile,
    last_feed_view,
    auth_overwrite,
    custom_fields,
    interactions,
    ignore_notifications,
    stats,
    status_log,
    provisioning,
    karma,
    deactivation

from
    {{ ref('playvox_api__users') }}
