-- stg_ashby_deel__referral_form_definitions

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
        referral_form_definition_id,

        -- Strings
        referral_form_definition_title,

        -- Numerics

        -- Booleans
        is_default_form,
        is_archived,

        -- Dates

        -- Timestamps
        referral_form_definition_updated_at,
        referral_form_definition_created_at,

        -- Semi-structured data
        form_definition

        -- Other

    from {{ source('shares', 'referral_form_definition') }}
)

select *
from final
