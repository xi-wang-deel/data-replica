-- int_database_model_details

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}

with deel_public as (
    select *
    from {{ ref('stg_deel_dbutils__database_model_details') }}
),

wiki as (
    select *
    from {{ ref('stg_deel_wiki__database_model_details') }}
),

netsuite as (
    select *
    from {{ ref('stg_netsuite_deel__database_model_details') }}
),

sorted as (
    select *
    from {{ ref('stg_sorted_dbutils__database_model_details') }}
),

db_union as (
    select
        table_id,
        table_db,
        table_schema,
        table_name,
        column_name,
        data_type,
        comment
    from deel_public

    union all

    select
        table_id,
        table_db,
        table_schema,
        table_name,
        column_name,
        data_type,
        comment
    from wiki

    union all

    select
        table_id,
        table_db,
        table_schema,
        table_name,
        column_name,
        data_type,
        comment
    from netsuite

    union all

    select
        table_id,
        table_db,
        table_schema,
        table_name,
        column_name,
        data_type,
        comment
    from sorted
),

-- Map to Snowflake tables and add is_sensitive boolean for Postgres columns
final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(
            ['dbu.table_db', 'dbu.table_schema', 'dbu.table_id', 'map.table_schema_snowflake', 'map.table_name_snowflake', 'column_name'
        ]) }} as unique_key,
        dbu.table_id,
        upper(dbu.table_db) as table_db_source,
        upper(dbu.table_schema) as table_schema_source,
        upper(dbu.table_name) as table_name_source,
        map.table_schema_snowflake,
        map.table_name_snowflake,
        upper(dbu.column_name) as column_name,
        dbu.data_type,
        dbu.comment as source_comment,
        coalesce(dbu.comment like '%<code><b>SENSITIVE</b></code>%', false) as is_sensitive -- Boolean for sensitive Postgres columns
    from db_union as dbu
        left join {{ ref('int_fivetran_table_mapping') }} as map
            on
                upper(dbu.table_schema) = map.table_schema_source
                and upper(dbu.table_name) = map.table_name_source
)

select *
from final
