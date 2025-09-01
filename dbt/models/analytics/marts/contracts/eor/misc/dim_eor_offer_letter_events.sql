-- dim_eor_offer_letter_events.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (
    select

        -- Primary Key
        offer_letter_event_id,

        -- IDs
        changed_by_profile_id,
        offer_letter_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Semi-structured data

        -- Other
        updated_at,
        created_at

    from {{ ref('stg_deel_offer_letter_stream__offer_letter_events') }}
)

select *
from final
