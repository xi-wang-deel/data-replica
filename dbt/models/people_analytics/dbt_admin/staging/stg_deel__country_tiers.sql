-- stg_deel__country_tiers

{{
  config(
    materialized = 'view',
  database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs

        -- Strings
        country,
        tier
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'country_tiers') }}
)

select * from final
