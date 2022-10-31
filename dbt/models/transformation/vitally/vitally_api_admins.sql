{{
  config(
    materialized = 'incremental',
    schema = 'vitally',
    tags = ['vitally', 'vitally_api'],
    unique_key = 'user_id',
    on_schema_change = 'append_new_columns'
  )
}}

select distinct
    nullif(id, '') as user_id,
    nullif(name, '') as name,
    nullif(email, '') as email,
    nullif(licensestatus, '') as license_status,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_user') }}