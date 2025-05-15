-- stg_deel_public_stream__hris_termination_reasons

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- IDs
        id as termination_reason_id,
        public_id as termination_reason_public_id,
        organization_id,

        -- Strings
        termination_reason,

        -- Numerics

        -- Booleans
        is_common,
        is_global_payroll,
        is_peo

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('deel_public_stream', 'hris_termination_reasons_live') }}
    where "_meta/op" != 'd'
)

select *
from final
