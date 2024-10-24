-- stg_deel_adjustments__on_demand_payroll.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as on_demand_payroll_id,
        legacy_id,
        contract_oid,
        submitted_by_id as submitted_by_profile_id,
        invoice_id,
        public_id,

        -- Strings
        status,
        initiated_by,

        -- Numerics

        -- Booleans
        active as is_active,

        -- Dates

        -- Timestamps
        estimated_payday::timestamp_ntz as estimated_payday_at,
        submitted_at::timestamp_ntz as submitted_at,
        deel_reviewed_at::timestamp_ntz as deel_reviewed_at,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

    from {{ source('deel_adjustments', 'on_demand_payroll') }}
    where _fivetran_deleted = false
)

select *
from final
