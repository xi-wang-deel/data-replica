-- stg_data_observability__fivetran_tables.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as fivetran_table_id,
        parent_id as fivetran_schema_id,
        connector_id,

        -- Strings
        name_in_source,
        name_in_destination

    from {{ source('data_observability', 'fivetran_tables') }}
)

select *
from final
