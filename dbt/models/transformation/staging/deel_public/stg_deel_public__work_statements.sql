-- stg_deel_public__work_statements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as work_statement_id,
        null::number as job_title_id,
        delegateeid as delegatee_id,
        null::number as seniority_id,
        contractid as contract_id,
        last_edited_by_profile_id,
        signed_by_client_profile_id,
        creator_profile_id,
        null::number as client_id,
        client_sign_status_changed_by_profile_id,
        contractor_sign_status_changed_by_profile_id,
        signed_by_contractor_profile_id,
        public_id,
        work_statement_payment_policy_id,

        -- Strings
        scale,
        cyclescale as cycle_scale,
        attachment,
        scope,
        clientsignature as client_signature,
        currency,
        paymentduetype as payment_due_type,
        specialclause as special_clause,
        customname as custom_name,
        null::varchar as job_title_name,
        status,
        attachment_filename,
        contractor_signature,
        contractor_sign_status,
        client_sign_notes,
        contractor_sign_notes,
        client_sign_status,
        sign_status,

        -- Numerics
        custompaymentduedays as custom_payment_due_days,
        firstpayment as first_payment,
        rate,
        firstcycleday as first_cycle_day,
        secondcycleday as second_cycle_day,
        cycleend as cycle_end,
        paymentduedays as payment_due_days,
        cycleendtype as cycle_end_type,
        terminationnoticedays as termination_notice_days,
        document_renderer_type,

        -- Booleans
        paybeforeweekends as is_pay_before_weekends,
        onlyclientreports as is_only_client_reports,

        -- Dates
        firstpaydate as first_pay_date,
        completiondate as completion_date,
        effectivedate as effective_date,
        first_pay_plain_date,
        completion_plain_date,
        effective_plain_date,
        to_be_applied_date,
        closest_affected_pay_date,

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        contractorsignedat::timestamp_tz as contractor_signed_at,
        contractor_sign_status_changed_at::timestamp_tz as contractor_sign_status_changed_at,
        clientsignedat::timestamp_tz as client_signed_at,
        attachment_updated_at::timestamp_tz as attachment_updated_at,
        signed_at::timestamp_tz as signed_at,
        last_edited_at::timestamp_tz as last_edited_at,
        expected_delete_as_declined_at::timestamp_tz as expected_delete_as_declined_at,
        expected_remind_to_approve_at::timestamp_tz as expected_remind_to_approve_at,
        reminded_to_approve_at::timestamp_tz as reminded_to_approve_at,
        to_be_applied_timestamp::timestamp_tz as to_be_applied_at,
        deletedat::timestamp_tz as deleted_at,

        -- Semi-structured
        amended_fields::text as amended_fields

    from {{ source('deel_public_stream', 'workstatements') }}
    where
        "_meta/op" != 'd'
        and deletedat is null
)

select *
from final
