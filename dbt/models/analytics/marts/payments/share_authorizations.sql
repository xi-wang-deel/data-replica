-- share_authorizations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'share_authorization_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

select
    -- IDs
    share_authorization_id,
    resource_id,
    created_by_profile_id,

    -- Strings
    oid,
    resource_type,

    -- Numerics

    -- Booleans
    is_revoked,

    -- Dates

    -- Timestamps
    created_at,
    updated_at,
    expired_at,
    revoked_at

    -- Semi-structured data

from {{ ref('stg_deel_public__share_authorizations') }}
