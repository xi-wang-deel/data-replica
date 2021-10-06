{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select

    name,
    id,
    active,
    alias,
    authenticity_token,
    chat_only,
    created_at,
    custom_role_id,
    details,
    email,
    external_id,
    last_login_at,
    locale,
    locale_id,
    moderator,
    notes,
    only_private_comments,
    organization_id,
    phone,
    remote_photo_url,
    restricted_agent,
    role,
    shared,
    shared_agent,
    suspended,
    signature,
    ticket_restriction,
    time_zone,
    two_factor_auth_enabled,
    updated_at,
    url,
    verified,
    'test' as custom_lead_or_contact_first_name
from {{ source('zendesk_support', 'user') }}
