-- stg_deel_earned_wage_access__withdrawals.sql

{{ config(
    materialized = 'view',
    schema = 'deel_earned_wage_access',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as ewa_withdrawals_id,
        organization_id,
        worker_id,
        payroll_report_item_id,
        method_uuid,
        payroll_event_id,
        payment_id,
        payment_request_id,
        off_cycle_payroll_event_id,
        -- Strings
        statement_name,
        statement_s3_url,
        currency,

        status,
        -- Numerics
        amount,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at
        -- Semi-structured data
    from {{ source('deel_earned_wage_access', 'withdrawals') }}
    where _fivetran_deleted = false
)

select *
from final
