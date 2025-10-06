-- stg_deel_benefits__benefit_settings.sql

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
        _fivetran_id as benefit_settings_id,
        legal_entity_id,
        benefit_id,

        -- Strings
        participation,

        -- Numerics
        from_work_hours_per_week,
        to_work_hours_per_week,

        -- Booleans
        is_for_part_time_contracts

    from {{ source('deel_benefits', 'benefit_settings') }}
    where _fivetran_deleted = false

)

select *
from final
