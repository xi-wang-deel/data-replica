-- eor_adjustment_requests.sql

{{
  config(
    materialized = 'view',
    unique_key = 'adjustment_request_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- IDs
        ieor.adjustment_request_id,
        ieor.adjustment_request_oid,
        ieor.legacy_eor_adjustment_id,
        ieor.eor_contract_id,
        ieor.hourly_report_id,
        ieor.adjuster_profile_id,
        ieor.reviewer_profile_id,
        ieor.expensify_id,
        ieor.s3_file_id,
        ieor.payroll_report_column_id,
        ieor.payroll_event_id,
        ieor.recurring_adjustment_request_id,
        ieor.fixed_adjustment_id,
        ieor.has_fixed_adjustment_from_quote_flow,
        ieor.adjustment_category_id,
        ieor.one_off_payment_id,
        ieor.last_verified_by_user_id,
        ieor.bop_first_verified_by_user_id,

        -- Strings
        ieor.description,
        ieor.adjuster_type,
        ieor.adjustment_type,
        ieor.status,
        ieor.payroll_event_reference,
        ieor.adjustment_title as title,
        ieor.payroll_verification_status,
        ieor.decline_reason,
        ieor.adjustment_category_name,
        ieor.adjustment_category_group_name,
        ieor.payroll_report_column_system_name,
        ieor.last_verification_status,
        ieor.last_verification_escalation_reason,
        ieor.last_verification_escalation_description,
        ieor.last_verification_reason,
        ieor.last_verification_description,
        ieor.last_verifier_email,
        ieor.first_bop_status,
        ieor.bop_first_verification_reason,
        ieor.bop_first_verification_description,
        ieor.bop_first_verifier_email,
        ieor.contract_currency,
        ieor.original_currency,

        -- Numerics
        ieor.contract_currency_amount,
        ieor.original_currency_amount,
        ieor.amount_usd,
        ieor.count_requires_clarification,
        ieor.count_awaiting_review,
        ieor.count_requires_clarification_new_supporting_docs,
        ieor.hours_from_client_review_to_bop_verification_or_now,
        ieor.hours_from_client_review_to_approval_or_now,
        ieor.hours_from_ready_to_followup_review_to_approval_or_now,
        ieor.count_new_supporting_docs_uploaded,
        ieor.hours_from_client_review_to_first_bop_verification,
        ieor.hours_from_client_review_to_last_bop_verification,

        -- Booleans
        ieor.is_recurring,
        ieor.is_payout_package_completed,
        ieor.is_last_verification_done_by_ai,
        ieor.is_awaiting_1st_review,
        ieor.is_awaiting_2nd_review,
        ieor.is_on_expenses_board,
        ieor.is_bop_sla_breached,
        ieor.is_total_processing_time_sla_breached,
        ieor.is_followup_review_sla_breached,

        -- Dates

        -- Timestamps
        ieor.reviewed_at,
        ieor.created_at,
        ieor.updated_at,
        ieor.last_verified_at,
        ieor.bop_first_verified_at,
        ieor.last_awaiting_review_verified_at

        -- Semi-structured data

    from {{ ref('int_eor_adjustment_requests') }} as ieor
)

select *
from final
