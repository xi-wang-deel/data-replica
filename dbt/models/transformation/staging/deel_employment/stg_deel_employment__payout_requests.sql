-- stg_deel_employment__payout_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::text as payout_request_id,
        payout_package_id::text as payout_package_id,
        payroll_id::text as payroll_event_id,
        third_party_id::text as third_party_id,
        contract_oid::text as contract_oid,
        employee_id::text as employee_id,

        -- Strings
        counterparty_name,
        bank_reference,
        status,
        third_party_default_payer,
        informational_status,

        -- Numerics
        try_to_number(amount::varchar) as amount,

        -- Booleans

        -- Dates
        due_date::timestamp_ntz as due_date,

        -- Timestamps
        payroll_start::timestamp_ntz as payroll_event_start,
        payroll_end::timestamp_ntz as payroll_event_end,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        deleted_at::timestamp_ntz as deleted_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payout_requests') }}
    where "_meta/op" != 'd'
)

select *
from final
