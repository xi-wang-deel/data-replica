{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_vitally',
    tags = ['vitally_api'],
    unique_key = 'conversation_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    enabled = false
  )
}}



select distinct
    nullif(id, '') as conversation_id,
    nullif(externalid, '') as external_id,
    nullif(subject, '') as subject,
    nullif(createdat, '')::timestamp_tz as created_at,
    nullif(updatedat, '')::timestamp_tz as updated_at,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_conversations') }}
