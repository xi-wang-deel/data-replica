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
        -- Primary Key
        id as hris_termination_reason_id,

        -- IDs
        public_id,
        organization_id,

        -- Strings
        termination_reason,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans
        is_global_payroll,
        is_peo,
        is_common,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        termination_types,

        -- Other
        flow_published_at

    from {{ source('deel_public_stream', 'hris_termination_reasons_live') }}
    where meta_op != 'd'
)

select *
from final
