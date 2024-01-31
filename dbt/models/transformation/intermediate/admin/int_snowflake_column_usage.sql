-- int_snowflake_column_usage.sql

{{ config(
    materialized = 'incremental',
    schema = 'admin',
    tags = ['daily'],
    on_schema_change = 'append_new_columns'
) }}

-- Inner join on Query History to keep only relevant records
with access_history_filtered as (

    select acc.*
    from {{ ref('stg_snowflake_security_monitoring__access_history_archive') }} as acc
        inner join {{ ref('stg_snowflake_security_monitoring__query_history_archive') }} as query
            on acc.query_id = query.query_id
    {% if is_incremental() %}
        where acc.query_start_time > (select max(query_start_time) from {{ this }}) --noqa
    {% endif %}

),

-- Flatten on table-level
tables_flattened as (
    select
        ahf.query_id,
        ahf.query_start_time,
        ahf.user_name,
        f.value:objectName::string as full_table_name,
        f.value as column_json,
        ahf.direct_objects_accessed
    from access_history_filtered as ahf, lateral flatten(input => direct_objects_accessed) as f
    where not is_null_value(column_json:columns)
),

-- Flatten on column-level
columns_flattened as (

    select distinct
        tf.query_id,
        tf.query_start_time,
        tf.user_name,
        tf.full_table_name as reference,
        split(tf.full_table_name, '.')[0]::string as db,
        split(tf.full_table_name, '.')[1]::string as table_schema,
        split(tf.full_table_name, '.')[2]::string as table_name,
        f.value:columnName::string as column_name
    from tables_flattened as tf, lateral flatten(input => column_json:columns) as f
),

-- Map Postgres table names to Snowflake table names to get "SENSITIVE" tag from Postgres
fivetran_mapping as (

    select distinct
        sch.name_in_source as table_schema_source,
        tbl.name_in_source as table_name_source,
        sch.name_in_destination as table_schema_destination,
        tbl.name_in_destination as table_name_destination
    from {{ ref('stg_data_observability__fivetran_tables') }} as tbl
        left join {{ ref('stg_data_observability__fivetran_schemas') }} as sch
            on tbl.fivetran_schema_id = sch.fivetran_schema_id

),

-- Add is_sensitive boolean
database_model_details as (
    select
        upper(map.table_schema_destination) as table_schema,
        upper(map.table_name_destination) as table_name,
        upper(dmd.column_name) as column_name,
        boolor_agg(coalesce(dmd.comment like '%<code><b>SENSITIVE</b></code>%', false)) as is_sensitive
    from {{ ref('int_database_model_details') }} as dmd
        left join fivetran_mapping as map
            on
                dmd.table_schema = map.table_schema_source
                and dmd.table_name = map.table_name_source
    group by all
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['cols.query_id', 'cols.reference', 'cols.column_name']) }} as unique_key,
        cols.query_id,
        cols.user_name,
        cols.query_start_time,
        cols.reference,
        cols.db,
        cols.table_schema,
        cols.table_name,
        cols.column_name,
        dmd.is_sensitive
    from columns_flattened as cols
        left join database_model_details as dmd
            on
                cols.db = 'RAW' -- Only include RAW usage for now. Other schemas will be included depending on column lineage
                and cols.table_schema = dmd.table_schema
                and cols.table_name = dmd.table_name
                and cols.column_name = dmd.column_name
)

select *
from final
