-- stg_ashby_deel__offers

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        offer_decided_at,
        offer_process_id,
        organization_id,
        offer_id,
        application_id,
        imported_id,

        -- Strings
        offer_acceptance_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        offer_created_at,
        offer_updated_at

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'offer') }}
)

select *
from final
