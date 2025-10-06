-- int_snowflake_column_usage.sql


{{ config(
    materialized = 'incremental',
    unique_key = 'unique_key',
    transient = false,
    schema = 'data_internal',
    tags = ['daily'],
    on_schema_change = 'append_new_columns',
    snowflake_warehouse = 'TRANSFORMING_S'
) }}

with access_history_filtered as (

    select acc.*
    from {{ ref('stg_snowflake_security_monitoring__access_history_archive') }} as acc

    -- Minimum date possible for Looker data. Earlier Access History (without Looker data) available upon request
    where
        acc.query_start_time >= '2023-11-22'
    {% if is_incremental() %} --noqa
        and acc.query_start_time > (select max(query_start_time) from {{ this }}) --noqa
    {% endif %} --noqa

),

query_history_filtered as (

    select
        query_id,
        query_text
    from {{ ref('stg_snowflake_security_monitoring__query_history_archive') }}
    -- Minimum date possible for Looker data. Earlier Access History (without Looker data) available upon request
    where
        start_time > '2023-11-22'
    {% if is_incremental() %} --noqa
        and start_time > (select max(query_start_time) from {{ this }}) --noqa
    {% endif %} --noqa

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
    from access_history_filtered as ahf, lateral flatten(input => ahf.direct_objects_accessed) as f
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
    from tables_flattened as tf, lateral flatten(input => tf.column_json:columns) as f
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
        iff(cols.user_name = 'LOOKER_USER', coalesce(lqh.user_email, 'unknown_looker_user'), u.email) as user_email_final,
        cols.query_start_time,
        cols.reference,
        cols.db,
        cols.table_schema,
        cols.table_name,
        cols.column_name,
        cols.user_name = 'LOOKER_USER' as is_looker_query,
        coalesce(lin.is_sensitive, false) as is_sensitive,
        contains(upper(qhf.query_text), upper(cols.column_name)) as is_explicit_select,
        is_looker_query or (user_email_final != 'deel_data@letsdeel.com' and user_name not like '%_USER') as is_human_user
    from columns_flattened as cols
        left join {{ ref('int_snowflake_column_lineage_paths') }} as lin
            on
                cols.reference = lin.table_reference
                and cols.column_name = lin.column_name
        left join {{ ref('int_looker_query_history') }} as lqh
            on cols.query_id = lqh.snowflake_query_id
        left join user_emails as u
            on coalesce(lqh.snowflake_user_name, cols.user_name) = u.name
        left join query_history_filtered as qhf
            on cols.query_id = qhf.query_id
)

select
    unique_key,
    query_id,
    user_name,
    user_name_raw,
    user_email_final as user_email,
    query_start_time,
    reference,
    db,
    table_schema,
    table_name,
    column_name,
    is_looker_query,
    is_sensitive,
    is_explicit_select,
    is_human_user
from final
