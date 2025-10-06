-- stg_snowflake_public__information_schema.sql

{{
  config(
    materialized = 'view',
    schema = 'snowflake_public',
    tags = ['daily'],
  )
}}

with final as (
    select
        table_catalog as db,
        table_schema,
        table_name,
        table_type,
        is_transient,
        created,
        last_altered
    from {{ source('analytics_information_schema', 'tables') }}
    where table_schema not in ('INFORMATION_SCHEMA')

    union all

    select
        table_catalog as db,
        table_schema,
        table_name,
        table_type,
        is_transient,
        created,
        last_altered
    from {{ source('transformation_information_schema', 'tables') }}
    where table_schema not in ('INFORMATION_SCHEMA')

    union all

    select
        table_catalog as db,
        table_schema,
        table_name,
        table_type,
        is_transient,
        created,
        last_altered
    from {{ source('raw_information_schema', 'tables') }}
    where table_schema not in ('INFORMATION_SCHEMA')

    union all

    select
        table_catalog as db,
        table_schema,
        table_name,
        table_type,
        is_transient,
        created,
        last_altered
    from {{ source('landing_information_schema', 'tables') }}
    where table_schema not in ('INFORMATION_SCHEMA')
)

select
    {{ dbt_utils.generate_surrogate_key(['db', 'table_schema', 'table_name']) }} as unique_key,
    concat(db, '.', table_schema, '.', table_name) as reference,
    *
from final
