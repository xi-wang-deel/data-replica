-- int_eor_time_offs_time_off_resources_joined.sql

{{
  config(
    materialized = 'table',
    unique_key = 'eor_time_off_id',
    schema = 'product',
    tags = ['hourly'],
    enabled = false
  )
}}

-- DEPRECATED: DO NOT USE!
with current_time_off_resources as (
    select *
    from {{ ref('stg_deel_hr__resources') }}
    where
        type = 'time_off'
),

resources_flattened as (
    select
        current_time_off_resources.resource_id,
        current_time_off_resources.type as resource_type,
        f.value as time_off_id
    from current_time_off_resources,
        lateral flatten(input => time_off_ids) as f
),

eor_time_offs as (
    select *
    from {{ ref('stg_deel_public__eor_time_offs') }}
),

final as (
    select
        -- IDs
        eor_time_offs.eor_time_off_id,
        eor_time_offs.eor_contract_id,
        resources_flattened.resource_id,

        -- Strings
        -- Numerics
        eor_time_offs.days_used,

        -- Booleans
        eor_time_offs._fivetran_deleted as is_deleted,
        iff(resources_flattened.time_off_id is null, false, true) as is_via_integration,

        -- Dates
        -- Timestamps
        eor_time_offs.created_at

    from eor_time_offs
        full join resources_flattened
            on eor_time_offs.eor_time_off_id = resources_flattened.time_off_id
)

select *
from final
