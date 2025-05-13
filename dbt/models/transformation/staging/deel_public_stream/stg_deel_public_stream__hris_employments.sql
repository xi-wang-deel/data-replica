-- stg_deel_public_stream__hris_employments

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
        id as hris_employment_id,

        -- IDs
        contract_id,
        hris_service_provider_id,
        client_legal_entity_id,
        contract_oid,
        invitation_oid,
        payment_cycle_id,
        hris_profile_id,
        team_id,
        profile_id,

        -- Strings
        amendment_status,
        payment_cycle_status,
        state,
        invitation_timezone,
        name,
        job_title,
        invitation_status,
        seniority_level,
        hiring_type,
        hiring_status,
        external_employee_number,
        "_meta/op" as meta_op,
        contract_coverage,
        country,
        worker_timezone,

        -- Numerics
        hourly_report_total,
        probation_period_days,

        -- Booleans
        is_primary,
        is_on_probation_period,
        has_active_termination,
        is_interview_process_required,
        is_eor_consultant_contract,
        is_voluntarily_left,
        is_archived,
        is_user_contract_deleted,
        is_ended,

        -- Dates
        start_date,

        -- Timestamps

        -- Semi-structured data


        -- Other
        invitation_send_at,
        flow_published_at,
        created_at,
        updated_at,
        completion_date

    from {{ source('deel_public_stream', 'hris_employments_live') }}
    where meta_op != 'd'
)

select *
from final
