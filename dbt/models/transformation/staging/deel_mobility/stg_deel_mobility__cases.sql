-- stg_deel_mobility__cases.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'case_id',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as case_id,
        case_type_id,
        contract_oid,
        applicant_id,
        organization_id,
        updated_by as updated_by_id,
        new_case_id,
        draft_contract_oid,
        created_by as created_by_id,
        visa_type_id,
        team_id,
        old_process_id,
        current_process_id,
        paralegal_agent_id,
        print_ship_agent_id,
        attorney_agent_id,
        ae_agent_id,
        gsc_agent_id,
        group_id,

        -- Strings
        country,
        status,
        closure_reason_type,
        closure_note,
        origin,
        applicant_type,
        salesforce_url,
        applicant_name,
        travel_purpose,
        travel_purpose_details,

        -- Numerics

        -- Booleans
        is_onboarding,
        shown_to_applicant_after_closure,
        shown_to_client_after_closure,
        is_for_client,
        generated_by_ai_assessment,

        -- Dates
        expected_completion_date::date as expected_completion_date,
        -- Timestamps

        created_at,
        updated_at,
        closed_at,
        hidden_at,
        deleted_at,
        salesforce_url_updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'cases') }}
    where
        _fivetran_deleted = false
)

select *
from final
