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
        id as workstatement_id,

        -- IDs
        signed_by_contractor_profile_id,
        client_sign_status_changed_by_profile_id,
        contractid,
        amended_work_statement_id,
        source_seniority_id,
        delegateeid,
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
        specialclause,
        seniority_level,
        sign_status,
        customname,
        client_sign_status,
        paymentduetype,
        sign_flow_type,
        attachment_filename,
        attachment,
        cyclescale,
        "_meta/op" as meta_op,
        currency,
        job_title_name,
        status,
        contract_static_document_filename,
        contractor_signature,
        clientsignature,
        client_sign_notes,
        seniority_name,
        scope,
        cycleendtype,

        -- Numerics
        rate,
        firstcycleday,
        terminationnoticedays,
        paymentduedays,
        custompaymentduedays,
        secondcycleday,
        firstpayment,
        cycleend,

        -- Booleans
        use_seniority_on_promote,
        use_job_title_on_promote,
        paybeforeweekends,
        onlyclientreports,

        -- Dates
        closest_payment_cycle_start_date,
        completion_plain_date,
        effective_plain_date,
        closest_affected_pay_date,
        first_pay_plain_date,
        initial_completion_date,
        to_be_applied_date,

        -- Timestamps

        -- Semi-structured data
        amended_fields,


        -- Other
        completiondate,
        flow_published_at,
        updatedat,
        signedat,
        last_edited_at,
        contractor_sign_status_changed_at,
        to_be_applied_timestamp,
        signed_at,
        reminded_to_approve_at,
        effectivedate,
        client_sign_status_changed_at,
        firstpaydate,
        clientsignedat,
        deletedat,
        expected_remind_to_approve_at,
        createdat,
        attachment_updated_at,
        expected_delete_as_declined_at,
        contractorsignedat

    from {{ source('deel_public_stream', 'workstatements_live') }}
    where meta_op != 'd'
)

select *
from final
