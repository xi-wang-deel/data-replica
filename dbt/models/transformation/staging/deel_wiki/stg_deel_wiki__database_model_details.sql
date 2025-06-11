-- stg_deel_wiki__database_model_details.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as table_id,
        -- Strings
        'wikijs_public_stream' as table_db,
        table_schema,
        table_name,
        column_name,
        data_type,
        comment,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at


        -- Semi-structured data

    from {{ source('wikijs_dbutils_stream', 'database_model_details') }}
    where "_meta/op" != 'd'
)

select *
from final
