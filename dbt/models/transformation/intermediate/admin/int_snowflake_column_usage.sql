-- int_snowflake_column_usage.sql

{{ config(
    materialized = 'incremental',
    schema = 'admin',
    tags = ['daily']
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
final as (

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
)

select
    {{ dbt_utils.generate_surrogate_key(['query_id', 'reference', 'column_name']) }} as unique_key,
    *
from final
