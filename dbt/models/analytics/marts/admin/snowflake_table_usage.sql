-- snowflake_table_usage.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['daily'],
    full_refresh = true
) }}

with table_spine as (
    select *
    from {{ ref('stg_snowflake_public__information_schema') }}
),

-- Inner join to keep only relevant records (RAW, TRANSFORMATION, and ANALYTICS tables)
final as (

    select distinct
        cols.query_id,
        cols.user_name,
        cols.query_start_time,
        cols.reference,
        cols.db,
        cols.table_schema,
        cols.table_name
    from {{ ref('int_snowflake_column_usage') }} as cols
        inner join table_spine as ts
            on cols.reference = ts.reference
    {% if is_incremental() %}
        where cols.query_start_time > (select max(this.query_start_time) from {{ this }} as this) --noqa
    {% endif %}

)

select
    {{ dbt_utils.surrogate_key(['query_id', 'reference']) }} as unique_key,
    *
from final
