-- stg_deel_integrations__survey_applications.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        id as survey_application_id,

        -- Strings
        logo_url,
        name,
        category,

        -- Numerics
        tier

        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from {{ source('deel_integrations', 'survey_applications') }}
    where _fivetran_deleted = false
)

select *
from final
