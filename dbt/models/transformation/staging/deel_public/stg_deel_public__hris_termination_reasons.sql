-- stg_deel_public__hris_termination_reasons.sql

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

    from {{ source('deel_public', 'hris_termination_reasons') }}
    where _fivetran_deleted = false
)

select *
from final
