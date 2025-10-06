-- stg_deel_time_tracking__contract_schedule_history

{{
  config(
    materialized = 'view',
    schema = 'deel_time_tracking',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        schedule_id,
        id as contract_schedule_history_id,
        organization_id,
        contract_id,

        -- Strings

        -- Numerics
        work_schedule_rules_version,

        -- Booleans
        -- Dates

        -- Timestamps
        effective_to,
        updated_at,
        effective_from,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_time_tracking', 'contract_schedule_history') }}
    where _fivetran_deleted = false
)

select *
from final
