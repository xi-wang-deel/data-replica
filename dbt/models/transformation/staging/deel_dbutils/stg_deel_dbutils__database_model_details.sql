-- stg_deel_dbutils__database_model_details.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as table_id,
        -- Strings
        'deel_public' as table_db,
        table_schema,
        table_name,
        column_name,
        data_type,
        comment,
        -- Numerics 

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced


        -- Semi-structured data

    from {{ source('deel_dbutils', 'database_model_details') }}
    where _fivetran_deleted = false
)

select *
from final
