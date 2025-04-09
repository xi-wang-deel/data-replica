--unified_adjustments.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with adjustments as (
    select * from {{ ref('int_adjustments') }}
),

contracts as (
    select * from {{ ref('int_contracts') }}
),

orgs as (
    select * from {{ ref('stg_deel_public__organizations') }}
),

-- Joining adjustment components with contracts and team
final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['a.adjustments_id', 'a.original_currency_amount', 'a.adjustment_at']) }} as unique_key,
        a.adjustments_id,
        a.adjustment_request_oid,
        a.contract_oid,
        a.organization_id,
        a.integration_id,
        a.reviewer_profile_id,
        a.adjuster_profile_id,
        a.on_demand_payroll_id,
        a.last_verified_by_user_id,
        a.review_id,
        a.deel_adjustment_category_id,
        a.adjustment_group_id,
        -- Strings
        a.integration_name,
        a.contract_type,
        a.adjustment_status,
        a.adjustment_title,
        a.original_currency,
        a.adjustment_category_label,
        a.category_group_label,
        c.name as worker_name,
        o.extracted_legal_company_name as legal_company_name,
        a.adjustment_type,
        a.country,
        a.payroll_verification_status,
        a.last_verification_reason,
        a.last_verification_description,
        a.last_verification_escalation_reason,
        a.last_verification_escalation_description,
        a.last_verifier_email,
        a.last_verification_status,
        a.decline_reason,
        a.review_status,
        a.review_reason,
        a.ai_review_result,
        a.ai_category_regulation_bopt_action,
        a.adjustment_group_name,
        a.adjustment_group_reason,
        a.adjustment_group_type,
        'https://prm.deel.com/verify-expenses/' || a.adjustment_request_oid as prm_expense_link,

        -- Numerics
        a.original_currency_amount,
        a.contract_currency_amount,
        a.adjustment_amount_usd,
        a.count_adjustment_attachments,
        a.hours_from_client_review_to_bop_verification_or_now,
        a.hours_from_client_review_to_first_bop_verification,
        a.hours_from_client_review_to_last_bop_verification,
        a.hours_from_client_review_to_approval_or_now,
        a.hours_from_ready_to_followup_review_to_approval_or_now,
        -- Booleans
        a.is_last_verification_done_by_ai,
        a.is_document_validated_by_ai,
        a.is_compliance_check_executed,
        a.is_bop_sla_breached,
        a.is_followup_review_sla_breached,
        a.is_awaiting_1st_review,
        a.is_awaiting_2nd_review,
        -- Dates

        -- Timestamps
        a.created_at,
        a.updated_at,
        a.adjustment_at,
        a.last_verified_at,
        a.reviewed_at,
        a.ai_reviewed_at,

        -- Semi structured data
        a.adjustments_compliance_issues,
        a.adjustments_ocr_issues

    from adjustments as a
        left join contracts as c
            on a.contract_oid = c.contract_oid
        left join orgs as o
            on a.organization_id = o.organization_id
)

select * from final
