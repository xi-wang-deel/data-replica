-- stg_deel_benefits__discrimination_benefits.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        _fivetran_id as discrimination_benefit_id,
        benefit_id,
        legal_entity_id,

        -- Strings

        -- Numerics
        from_work_hours_per_week,
        to_work_hours_per_week,

        -- Booleans
        is_for_part_time_contracts,

        -- Dates

        -- Timestamps
        _fivetran_synced as updated_at

    -- Semi-structured data
    from
        {{ source('deel_benefits', 'discrimination_benefits') }}
    where _fivetran_deleted = false
)

select *
from final
