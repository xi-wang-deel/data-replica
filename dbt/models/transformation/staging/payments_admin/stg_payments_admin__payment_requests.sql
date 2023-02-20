{{ config(
    materialized = "view",
    schema = "payments_admin",
    tags = ["hourly", "transform"]
) }}

select
    -- IDs
    aprs.request_id,
    aprs.external_id,
    aprs.legal_entity_id,
    aprs.payroll_id,
    aprs.beneficiary_id,
    aprs.beneficiary_profile_id,
    aprs.payout_package_id,

    -- Strings
    aprs.manual_psp,
    aprs.purpose_code,
    aprs.product,
    aprs.status,
    aprs.employment_country,
    aprs.initiated_via,
    aprs.legal_entity_name,
    aprs.beneficiary_name,
    aprs.beneficiary_type,
    coalesce(
            aprs.beneficiary_details['bankName'],
            aprs.beneficiary_details['BankName'],
            aprs.beneficiary_details['bank_name'],
            aprs.beneficiary_details['Bank Name'],
            aprs.beneficiary_details['bankname'],
            aprs.beneficiary_details['Bank'],
            aprs.beneficiary_details['bank']
    )::text as beneficiary_bank_name,
    coalesce(
            aprs.beneficiary_details['accountNumber'],
            aprs.beneficiary_details['recipientsAccountNumber'],
            aprs.beneficiary_details['Account number'],
            aprs.beneficiary_details['Account Number'],
            aprs.beneficiary_details['bankaccountNumber'],
            aprs.beneficiary_details['bankAccountNumber'],
            aprs.beneficiary_details['AccountNumber'],
            aprs.beneficiary_details['Account Number:'],
            aprs.beneficiary_details['bank_account_number']
    )::text as beneficiary_account_number,
    aprs.debtor_details['provider']::text as debtor_provider,
    aprs.payment_reference,
    aprs.currency,

    -- Numerics
    aprs.amount,

    -- Booleans
    aprs.payroll_is_offcycle,

    -- Dates
    aprs.payroll_cycle_start,
    aprs.payroll_cycle_end,

    -- Timestamps
    aprs.max_arrival_time,
    aprs.initiated_at as request_initiated_at,
    aprs.created_at as request_created_at,
    aprs.updated_at as request_updated_at,
    aprs.deleted_at as request_deleted_at,

    -- JSON
    aprs.psp_request_payload,
    aprs.psp_response_payload,
    aprs.payment_request_payload,
    aprs.beneficiary_details,
    aprs.debtor_details
from {{ active_snapshot('payment_request_snapshot') }} as aprs
