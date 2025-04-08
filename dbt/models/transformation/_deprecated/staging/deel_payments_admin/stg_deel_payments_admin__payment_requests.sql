-- stg_deel_payments_admin__payment_requests.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payments_admin',
    tags = ['hourly', 'transform'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        id as request_id,
        request_id as payment_request_id,
        external_id,
        legal_entity_id,
        payroll_id,
        beneficiary_id,
        beneficiary_profile_id,
        payout_package_id,

        -- Strings
        manual_psp,
        purpose_code,
        product,
        status,
        employment_country,
        initiated_via,
        legal_entity_name,
        beneficiary_name,
        beneficiary_type,
        coalesce(
            beneficiary_details['bankName'],
            beneficiary_details['BankName'],
            beneficiary_details['bank_name'],
            beneficiary_details['Bank Name'],
            beneficiary_details['bankname'],
            beneficiary_details['Bank'],
            beneficiary_details['bank']
        )::text as beneficiary_bank_name,
        coalesce(
            beneficiary_details['accountNumber'],
            beneficiary_details['recipientsAccountNumber'],
            beneficiary_details['Account number'],
            beneficiary_details['Account Number'],
            beneficiary_details['bankaccountNumber'],
            beneficiary_details['bankAccountNumber'],
            beneficiary_details['AccountNumber'],
            beneficiary_details['Account Number:'],
            beneficiary_details['bank_account_number']
        )::text as beneficiary_account_number,
        debtor_details['provider']::text as debtor_provider,
        payment_reference,
        currency,
        payout_type,
        payer,

        -- Numerics
        amount,

        -- Booleans
        payroll_is_offcycle,

        -- Dates
        payroll_cycle_start,
        payroll_cycle_end,

        -- Timestamps
        max_arrival_time,
        initiated_at as request_initiated_at,
        created_at as request_created_at,
        updated_at as request_updated_at,
        deleted_at as request_deleted_at,

        -- JSON
        psp_request_payload,
        psp_response_payload,
        payment_request_payload,
        beneficiary_details,
        debtor_details
    from {{ source('deel_payments_admin', 'paymentrequests') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
