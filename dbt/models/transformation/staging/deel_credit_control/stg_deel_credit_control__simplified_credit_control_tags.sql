-- stg_deel_credit_control__simplified_credit_control_tags

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        tag_rank,
        -- Strings
        tag_label,
        simplified_status

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ ref('simplified_credit_control_tags') }}
)

select *
from final
