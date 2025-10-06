-- stg_fivetran_deel__incremental_mar.sql

{{
  config(
    materialized = 'view',
    schema = 'fivetran_deel',
    tags = ['fivetran']
  )
}}

with final as (
    select
        -- IDs
        -- couldn't find unique key. I think there are dupes
        destination_id,
        connector_id,

        -- Strings
        schema_name,
        table_name,
        sync_type,
        free_type,

        -- Numerics
        incremental_rows,

        -- Booleans

        -- Dates
        measured_date,

        -- Timestamp
        _fivetran_synced as synced_at,
        updated_at

    from {{ source('fivetran_log', 'incremental_mar') }}
)

select *
from final
