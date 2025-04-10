-- stg_deel_payments_admin__payment_request_parts.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payments_admin',
    tags = ['hourly', 'transform'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        id as payment_request_part_id,
        payment_request_id::integer as payment_request_id,
        request_id::varchar(100) as request_id,
        external_id::varchar(100) as external_id,
        method_chain_id::varchar(100) as method_chain_id,
        method_uuid,

        -- Strings
        manual_psp::varchar(100) as manual_psp,
        provider_ref::varchar(100) as provider_ref,
        status,
        automation_status,
        automation_result['message'] as automation_result_message,
        automation_result['name'] as automation_result_name,
        automation_result['reason'] as automation_result_reason,

        -- Numerics
        amount::number(17, 4) as amount,
        funds_distribution::integer as funds_distribution,
        retried_with::integer as retried_with,

        -- Booleans
        is_manually_paid::boolean as is_manually_paid,
        is_debit_confirmed::boolean as is_debit_confirmed,
        is_automation_triggered::boolean as is_automation_triggered,

        -- Dates

        -- Timestamps
        created_at::timestampntz as created_at,
        updated_at::timestampntz as updated_at,
        initiated_at::timestampntz as initiated_at,
        execution_date::timestampntz as execution_date,

        -- JSON
        beneficiary_details,
        automation_result,
        debtor_details,
        payment_request_payload,
        psp_request_payload,
        psp_response_payload,
        debit_confirmation_data
    from {{ source('deel_payments_admin', 'payment_request_parts') }}
    where
        true
        and _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
