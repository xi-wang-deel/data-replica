{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select

    id, created_at,
    details,
    external_id,
    group_id,
    name,
    notes,
    shared_comments,
    shared_tickets,
    updated_at,
    url,
    'test' as custom_account_type,
    'test' as custom_company
from {{ source('zendesk_support', 'organization') }}
