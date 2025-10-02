--stg_deel_payments__payment_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payment_request_id,
        client_ref,
        payment_package_id,
        beneficiary_id,
        method_uuid,
        aggregated_to,
        iff(data['clientLegalEntityId'] = '', null, data['clientLegalEntityId'])::integer as client_legal_entity_id, --fix to cast empty values as integer
        data['paymentReference']::string as payment_reference,
        -- Strings
        method_client_ref,
        source_country,
        currency,
        status,
        payout_type,
        payer,
        data['purposeCode']::string as purpose_code,
        -- Numerics
        ROUND(amount, 2) as amount,
        -- Booleans
        coalesce(payout_type ilike '%offcycle%', false) as is_payroll_offcycle,
        is_aggregated,
        last_credit_control_check,
        last_credit_control_check = false as is_payment_request_blocked,
		case
			when last_credit_control_check = false then 'Blocked'
			when last_credit_control_check = true then 'Approved'
			when last_credit_control_check is null then 'Skipped'
		end as cc_status,

        -- Dates

        -- Timestamps
        due_date::timestamp_ntz as due_date,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        deleted_at::timestamp_ntz as deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(clearing_file_s3_key) as clearing_file_s3_key,
        parse_json(data) as data,
        parse_json(last_credit_control_criteria_check) as last_credit_control_criteria_check,

    from {{ source('deel_payments_stream', 'payment_requests') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
