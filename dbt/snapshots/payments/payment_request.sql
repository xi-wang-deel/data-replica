
{% snapshot payment_request_snapshot %}

{{
    config(
        tags = ['hourly', 'payment_snapshot', 'snapshot'],
        target_schema = 'deel_payments_admin',
        unique_key = 'request_id',
        strategy = 'check',
        check_cols = 'all',
        enabled = false,
    )
}}

-- this snapshot is disabled

select
    id as request_id,
    external_id,
    legal_entity_id,
    payroll_id,
    beneficiary_id,
    beneficiary_profile_id,
    payout_package_id,
    psp_request_payload,
    psp_response_payload,
    payment_request_payload,
    manual_psp,
    debtor_details,
    legal_entity_name,
    beneficiary_details,
    beneficiary_name,
    beneficiary_type,
    purpose_code,
    product,
    currency,
    amount,
    status,
    employment_country,
    initiated_via,
    payroll_is_offcycle,
    payment_reference,
    max_arrival_time,
    payroll_cycle_start,
    payroll_cycle_end,
    initiated_at,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_payments_admin', 'paymentrequests') }}

{% endsnapshot %}
