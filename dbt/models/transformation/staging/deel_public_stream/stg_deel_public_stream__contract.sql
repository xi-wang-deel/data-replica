-- stg_deel_public_stream__contract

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
        id as contract_id,

        -- IDs
        job_title_id,
        eor_team_id,
        team_id,
        signature_request_id,
        organization_id,
        hris_profile_id,
        oid as contract_oid,
        creator_id,
        seniority_id,
        client_id,
        client_legal_entity_id,
        contractor_legal_entity_id,
        document_template_id,
        template_id,
        contractor_id,
        is_paid_outside_of_deel,

        -- Strings
        who_reports,
        timezone,
        job_title_name,
        expected_contractor_email,
        name,
        note,
        special_clause,
        state,
        country,
        document_renderer_type,
        missing_onboarding_data_reject_reason,
        invited_client_email,
        work_permit_type,
        currency,
        attachment,
        first_sign,
        "_meta/op" as meta_op,
        contractor_expected_first_name,
        shield_shielded_status,
        contractor_expected_last_name,
        status,
        invited_contractor_email,
        contractor_signature,
        contract_type,
        description,
        pdf,
        client_signature,

        -- Numerics
        termination_notice_days,
        withholding_tax_percentage,
        initial_termination_notice_days,

        -- Booleans
        is_main_income,
        country_specific_check_items_done,
        is_attachment_signed,
        skip_releasing_balance,

        -- Dates
        completion_plain_date,
        effective_plain_date,
        initial_effective_plain_date,

        -- Timestamps

        -- Semi-structured data
        data,

        -- Other
        termination_notice_date,
        effective_date,
        updated_at,
        contractor_signed_at,
        completed_at,
        activated_at,
        additional_information_reviewed_at,
        initial_effective_date,
        deactivated_at,
        deleted_at,
        signed_completion_date,
        created_at,
        cancelled_at,
        client_signed_at,
        completion_date,
        flow_published_at

    from {{ source('deel_public_stream', 'contract_live') }}
    where "_meta/op" != 'd'
)

select *
from final
