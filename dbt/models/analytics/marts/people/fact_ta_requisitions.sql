-- fact_ta_requisitions.sql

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
        -- Strings
        openings_latest_versions_headcount_type as headcount_type,

        -- Numerics
        regexp_replace(time_to_fill, '[^0-9]', '')::number as time_to_fill,

        -- Timestamps
        inserted_at

    from
        {{ source('google_sheets_inhouse_ingestion', 'ashby_requisitions') }}
)

select *
from final
