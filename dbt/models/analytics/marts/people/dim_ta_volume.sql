-- dim_ta_volume.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
  )
}}


with final as (
    select
        -- Numerics
        regexp_replace(count, '[^0-9]', '')::number as count,

        -- Dates
        month::date as month,

        -- Timestamps
        inserted_at

    from
        {{ source('google_sheets_inhouse_ingestion', 'volume') }}
)

select *
from final
