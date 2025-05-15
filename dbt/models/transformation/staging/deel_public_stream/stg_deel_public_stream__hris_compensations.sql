-- stg_deel_public_stream__hris_compensations

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_compensation_id,

        -- IDs
        hris_employment_id,
        organization_id,

        -- Strings
        case
            when scale = 'H' then 'hourly'
            when scale = 'Y' then 'annual'
            else lower(scale)
        end as scale,
        cycle_scale,
        currency,
        compensation_type,
        "_meta/op" as meta_op,
        variable_compensation_type,

        -- Numerics
        rate,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        flow_published_at,
        updated_at,
        created_at

    from {{ source('deel_public_stream', 'hris_compensations_live') }}
    where meta_op != 'd'
)

select *
from final
