-- dim_requisitions.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        requisition_id,
        public_id,
        organization_id,
        approval_policy_id,
        created_by_id,
        updated_by_id,

        -- Strings
        title,
        requisition_status,
        contract_length_type,
        employment_type,
        currency,
        rate_scale,
        work_mode,
        job_description,
        contract_type,
        close_reason,
        close_note,
        locations,
        active_assigned_partners,
        industry,
        job_family,
        service_status,

        -- Booleans
        has_any_candidate,
        has_automatching_request,
        has_automatching_result,
        has_sales_touchpoint,
        has_comments,
        has_comments_both_parties,

        -- Numerics
        count_of_candidates,
        count_of_candidates_with_contract,
        count_of_candidates_pending_approval,
        quantity,
        yoe_min,
        hours_per_month,
        rate_max,
        rate_min,
        count_of_accepted_automatching_suggestions,

        -- Timestamps
        start_date,
        end_date,
        status_updated_at,
        activated_at,
        deactivated_at,
        created_at,
        updated_at
    from {{ ref('int_requisitions') }}
)

select *
from final
