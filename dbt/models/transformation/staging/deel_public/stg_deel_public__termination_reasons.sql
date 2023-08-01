-- stg_deel_public__termination_reasons

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as termination_reason_id,

        -- Strings
        name as termination_reason,
        type as termination_type,
        frequency

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('deel_public', 'termination_reasons') }}
    where _fivetran_deleted = false
)

select *
from final
