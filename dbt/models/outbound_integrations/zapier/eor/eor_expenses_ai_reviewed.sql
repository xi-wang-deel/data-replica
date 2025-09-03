-- eor_expenses_ai_reviewed.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with unified_adjustments as (
    select *
    from {{ ref('unified_adjustments') }}
    where
        contract_type = 'eor'
        and adjustment_status in ('APPROVED', 'DISBURSE_SCHEDULED', 'REIMBURSED')
        and on_demand_payroll_id is null
        and adjustment_type = 'EXPENSE'
        and is_last_verification_done_by_ai = true
),

dim_contracts as (
    select *
    from {{ ref('dim_contracts') }}
),

adjustments_compliance_issues as (
    select *
    from {{ ref('adjustments_compliance_issues') }}
),

adjustments_ai_verify_adjustment_histories as (
    select *
    from {{ ref('adjustments_ai_verify_adjustment_histories') }}
),

final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key([
            'ua.adjustments_id',
            'coalesce(cast(aavah.attachment_id as string), \'NO_AI_HISTORY\')',
            'coalesce(cast(aci.adjustment_compliance_issue_id as string), \'NO_COMPLIANCE_ISSUE\')'
        ]) }} as eor_expenses_ai_reviewed_id,

        -- IDs
        ua.adjustments_id,
        ua.contract_oid,

        -- Strings
        ua.prm_expense_link,
        ua.contract_type,
        ua.adjustment_status,
        ua.adjustment_title,
        ua.adjustment_type,
        ua.adjustment_category_label,
        ua.original_currency,
        ua.ai_review_result,
        ua.last_verifier_email,
        ua.payroll_verification_status,
        aavah.ai_server_response,
        aavah.result,
        aavah.review_failure_reason,
        aci.issue,
        aci.permitted_document_types,
        dc.employment_country,

        -- Booleans
        ua.is_last_verification_done_by_ai,

        -- Dates

        -- Timestamps
        ua.created_at,
        ua.reviewed_at,
        ua.ai_reviewed_at,
        ua.last_verified_at,

        -- Numerics
        ua.original_currency_amount,
        ua.adjustment_amount_usd

        -- Semi-structured data

        -- Other

    from unified_adjustments as ua
        left join dim_contracts as dc
            on ua.contract_oid = dc.contract_oid
        left join adjustments_compliance_issues as aci
            on ua.adjustments_id = aci.adjustment_id
        left join adjustments_ai_verify_adjustment_histories as aavah
            on ua.adjustments_id = aavah.adjustment_id
    group by all
)

select * from final
