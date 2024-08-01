{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'openreplay',
    tags = ['openreplay_api'],
    on_schema_change = 'sync_all_columns'
  )
}}


select
    pagetitle,
    active,
    live,
    sessionid,
    metadata,
    userid,
    useruuid,
    projectkey,
    revid,
    timestamp,
    trackerversion,
    issnippet,
    useros,
    userbrowser,
    userbrowserversion,
    userdevice,
    userdevicetype,
    usercountry,
    projectid,
    current_timestamp as dbt_updated_at
from {{ source('api', 'openreplay_api_assist_sessions') }}