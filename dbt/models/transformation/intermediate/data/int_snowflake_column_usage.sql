-- int_snowflake_column_usage.sql

{{ config(
    materialized = 'incremental',
    schema = 'admin',
    tags = ['daily'],
    on_schema_change = 'append_new_columns'
) }}

with access_history_filtered as (

    select acc.*
    from {{ ref('stg_snowflake_security_monitoring__access_history_archive') }} as acc

    -- Minimum date possible for Looker data. Earlier Access History (without Looker data) available upon request
    where
        acc.query_start_time >= '2023-11-22'
        {% if is_incremental() %}
        and acc.query_start_time > (select max(query_start_time) from {{ this }}) --noqa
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

user_emails as (

    select
        name,
        email
    from {{ ref('stg_snowflake_security_monitoring__t_users_archive') }}
    qualify row_number() over (partition by name order by run_timestamp desc) = 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['cols.query_id', 'cols.reference', 'cols.column_name']) }} as unique_key,
        cols.query_id,
        coalesce(lqh.snowflake_user_name, cols.user_name) as user_name,
        cols.user_name as user_name_raw,
        coalesce(lqh.user_email, u.email) as user_email,
        cols.query_start_time,
        cols.reference,
        cols.db,
        cols.table_schema,
        cols.table_name,
        cols.column_name,
        cols.user_name = 'LOOKER_USER' as is_looker_query,
        coalesce(lin.is_sensitive, false) as is_sensitive,
        contains(upper(lqh.query_text), upper(cols.column_name)) as is_explicit_select
    from columns_flattened as cols
        left join {{ ref('int_snowflake_column_lineage_paths') }} as lin
            on
                cols.reference = lin.table_reference
                and cols.column_name = lin.column_name
        left join {{ ref('int_looker_query_history') }} as lqh
            on cols.query_id = lqh.snowflake_query_id
        left join user_emails as u
            on coalesce(lqh.snowflake_user_name, cols.user_name) = u.name
)

select *
from final
