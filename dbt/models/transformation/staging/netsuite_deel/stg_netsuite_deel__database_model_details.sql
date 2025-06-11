-- stg_netsuite_deel__database_model_details.sql

{{
  config(
    materialized = 'view',
    schema = 'netsuite_pg_public',
    unique_key = 'table_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as table_id,
        -- Strings
        'netsuite_pg_public' as table_db,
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

    from {{ source('netsuite_pg_dbutils', 'database_model_details') }}
    where _fivetran_deleted = false
)

select *
from final
