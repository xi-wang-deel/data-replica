-- stg_deel_public_stream__workstatements

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as work_statement_id,

        -- IDs
        signed_by_contractor_profile_id,
        client_sign_status_changed_by_profile_id,
        contractid as contract_id,
        amended_work_statement_id,
        source_seniority_id,
        delegateeid as delegatee_id,
        signature_request_id,
        work_statement_payment_policy_id,
        signed_by_client_profile_id,
        creator_profile_id,
        last_edited_by_profile_id,
        contractor_sign_status_changed_by_profile_id,
        compensation_pending_change_id,
        public_id,
        source_job_title_id,
        organization_id,

        -- Strings
        document_renderer_type,
        contract_static_document_key,
        scale,
        contractor_sign_status,
        contractor_sign_notes,
        specialclause as special_clause,
        seniority_level,
        sign_status,
        customname as custom_name,
        client_sign_status,
        paymentduetype as payment_due_type,
        sign_flow_type,
        attachment_filename,
        attachment,
        cyclescale as cycle_scale,
        "_meta/op" as meta_op,
        currency,
        job_title_name,
        status,
        contract_static_document_filename,
        contractor_signature,
        clientsignature as client_signature,
        client_sign_notes,
        seniority_name,
        scope,
        cycleendtype as cycle_end_type,

        -- Numerics
        rate,
        firstcycleday as first_cycle_day,
        terminationnoticedays as termination_notice_days,
        paymentduedays as payment_due_days,
        custompaymentduedays as custom_payment_due_days,
        secondcycleday as second_cycle_day,
        firstpayment as first_payment,
        cycleend as cycle_end,

        -- Booleans
        use_seniority_on_promote,
        use_job_title_on_promote,
        paybeforeweekends as is_pay_before_weekends,
        onlyclientreports as is_only_client_reports,

        -- Dates
        closest_payment_cycle_start_date,
        completion_plain_date,
        effective_plain_date,
        closest_affected_pay_date,
        first_pay_plain_date,
        initial_completion_date,
        to_be_applied_date,

        -- Semi-structured
        amended_fields::text as amended_fields,

        -- Other (timestamps and extra dates)
        completiondate as completion_date,
        flow_published_at,
        updatedat as updated_at,
        signedat as signed_at,
        last_edited_at,
        contractor_sign_status_changed_at,
        to_be_applied_timestamp as to_be_applied_at,
        reminded_to_approve_at,
        effectivedate as effective_date,
        client_sign_status_changed_at,
        firstpaydate as first_pay_date,
        clientsignedat as client_signed_at,
        deletedat as deleted_at,
        expected_remind_to_approve_at,
        createdat as created_at,
        attachment_updated_at,
        expected_delete_as_declined_at,
        contractorsignedat as contractor_signed_at

    from {{ source('deel_public_stream', 'workstatements_live') }}
    where meta_op != 'd'
)

select *
from final
