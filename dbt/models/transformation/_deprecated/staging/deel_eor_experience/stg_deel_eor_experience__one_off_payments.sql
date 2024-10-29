-- stg_deel_eor_experience__one_off_payments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    enabled = False
  )
}}

with final as (
    select
        -- IDs
        id as one_off_payment_id,
        public_id,
        eor_contract_id,
        invoice_id,
        submitted_by as submitted_by_profile_id,
        payrolleventid as payroll_event_id,

        -- Strings
        status,
        initiated_by as one_off_payment_initiated_by,

        -- Numerics

        -- Booleans
        active as is_active,

        -- Dates

        -- Timestamps
        estimated_payday,
        deel_reviewed_at,
        submitted_at,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_eor_experience', 'one_off_payments') }}
    where _fivetran_deleted = false
)

select *
from final
