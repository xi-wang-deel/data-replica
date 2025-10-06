-- int_fivetran_table_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}

-- Map Fivetran source table names to Snowflake table names
with final as (

    select distinct
        upper(sch.name_in_source) as table_schema_source,
        upper(tbl.name_in_source) as table_name_source,
        upper(sch.name_in_destination) as table_schema_snowflake,
        upper(tbl.name_in_destination) as table_name_snowflake
    from {{ ref('stg_data_observability__fivetran_tables') }} as tbl
        left join {{ ref('stg_data_observability__fivetran_schemas') }} as sch
            on tbl.fivetran_schema_id = sch.fivetran_schema_id

)

select *
from final
