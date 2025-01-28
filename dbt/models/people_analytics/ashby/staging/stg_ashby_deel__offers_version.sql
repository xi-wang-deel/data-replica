-- stg_ashby_deel__offers_version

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
        organization_id,
        offer_id,
        author_id,
        imported_id,
        offer_version_id,
        skip_approval_set_by_user_id,
        opening_id,
        decided_at,

        -- Strings
        acceptance_status,
        currency_display,
        approval_status,
        number_format_locale,

        -- Numerics
        imported_version_number,

        -- Booleans

        -- Dates

        -- Timestamps
        offer_version_updated_at,
        offer_version_created_at,

        -- Semi-structured data
        custom_fields

        -- Other

    from {{ source('shares', 'offer_version') }}
)

select *
from final
