-- stg_ashby_deel__referrals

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
        author_id,
        source_form_definition_id,
        application_id,
        organization_id,
        referrer_id,
        referral_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        referral_updated_at,
        referral_created_at,

        -- Semi-structured data
        submitted_referral_form

        -- Other

    from {{ source('shares', 'referral') }}
)

select *
from final
