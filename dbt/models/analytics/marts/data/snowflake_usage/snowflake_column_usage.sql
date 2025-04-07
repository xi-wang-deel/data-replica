-- snowflake_column_usage.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'unique_key',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily'],
    on_schema_change = 'append_new_columns'
) }}

with table_spine as (
    select *
    from {{ ref('stg_snowflake_public__information_schema') }}
),

-- Inner join to keep only relevant records (RAW, TRANSFORMATION, and ANALYTICS tables)
final as (

    select
        cols.unique_key,
        cols.query_id,
        cols.user_name,
        cols.user_name_raw,
        cols.user_email,
        cols.query_start_time,
        cols.reference,
        cols.db,
        cols.table_schema,
        cols.table_name,
        cols.column_name,
        cols.is_looker_query,
        cols.is_sensitive,
        cols.is_explicit_select,
        cols.is_human_user
    from {{ ref('int_snowflake_column_usage') }} as cols
        inner join table_spine as ts
            on cols.reference = ts.reference
    {% if is_incremental() %}
        where cols.query_start_time > (select max(this.query_start_time) from {{ this }} as this) --noqa
    {% endif %}

)

select *
from final
