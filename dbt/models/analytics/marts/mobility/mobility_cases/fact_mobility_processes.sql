-- fact_mobility_processes

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'process_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        process_id,
        case_id,
        agent_id,
        hrx_agent_id,
        gm_agent_id,
        csm_agent_id,
        document_type_id,
        legal_entity_id,
        last_status_changed_by_id,

        hrx_agent,
        gm_agent,
        csm_agent,
        process_status_name,
        process_status_kind,
        process_type_name,
        rejection_reason,
        rejection_additional_details,

        minutes_in_in_review,
        minutes_in_awaiting_documents,
        minutes_in_awaiting_information,
        minutes_in_eligible,
        minutes_in_new,
        minutes_in_application_preparation,
        minutes_in_document_review,
        minutes_in_with_authorities,
        minutes_in_local_procedures,
        minutes_in_information_intake,
        minutes_in_processing_request,
        minutes_in_application_shipped,
        minutes_in_intake_review,
        minutes_in_case_strategy_drafting,
        minutes_in_in_progress,
        minutes_in_application_shipping,
        minutes_in_application_client_review,
        minutes_in_application_attorney_review,
        minutes_in_case_strategy_attorney_review,
        minutes_in_final_attorney_review,
        minutes_in_case_strategy_client_review,
        minutes_in_application_review,

        is_closed,
        is_approved,
        is_rejected,
        is_completed_before_eta,
        has_rfe,

        expected_completion_date,
        rfe_deadline_date,

        last_status_change_at,
        deleted_at,
        created_at,
        updated_at,
        closed_at

    from {{ ref('int_mobility_processes') }}
)

select * from final
