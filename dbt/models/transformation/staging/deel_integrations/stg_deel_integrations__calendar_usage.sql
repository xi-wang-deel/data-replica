-- stg_deel_integrations__calendar_usage.sql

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
        id as calendar_usage_id,
        organization_id,

        -- Strings

        -- Numerics
        total as count_times_link_used,

        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ source('deel_integrations', 'calendar_usage') }}
    where _fivetran_deleted = false
)

select *
from final
