-- fact_payout_requests

{{ config(
    materialized = 'view',
    unique_key = 'payout_request_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payout_request_id,
        payout_package_id,
        payroll_event_id,
        third_party_id,
        contract_oid,
        invoice_id,
        employee_id,

        -- Strings
        bank_reference,
        status as last_payout_request_status,
        payout_request_payment_timeliness,
        third_party_default_payer,
        informational_status,

        -- Numerics
        amount,

        -- Booleans

        -- Dates
        payout_request_due_date,

        -- Timestamps
        first_request_created_at,
        last_request_created_at,
        first_request_approved_at,
        last_request_approved_at,
        first_request_payment_done_at,
        last_request_payment_done_at,
        payout_request_deleted_at

    from {{ ref('int_payout_requests_enriched') }}
)

select *
from final
