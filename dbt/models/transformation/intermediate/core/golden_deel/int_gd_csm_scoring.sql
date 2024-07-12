--int_gd_csm_scoring.sql

{{ config(
    materialized = 'table',
    schema = 'product',
    unique_key = 'organization_id',
    tags = ['hourly', 'product'],
) }}

with product_hub as (
    select *
    from {{ ref('int_gd_product_hub') }}
),

csm_scoring as (
    select
        product_hub.organization_id,
        --FEATURE POINTS
        iff(product_hub.workflows_usage_level = 'adopted', 1, 0) as points_feature_workflows,
        iff(product_hub.org_chart_usage_level = 'adopted', 1, 0) as points_feature_org_chart,
        iff(product_hub.deel_hr_usage_level = 'adopted', 2, 0) as points_feature_deel_hr,
        iff(product_hub.roles_usage_level = 'adopted', 1, 0) as points_feature_roles,
        iff(product_hub.equipment_usage_level = 'adopted', 1, 0) as points_feature_equipment,
        iff(product_hub.autopay_usage_level = 'adopted', 1, 0) as points_feature_autopay,
        iff(product_hub.documents_usage_level = 'adopted', 1, 0) as points_feature_documents,
        iff(product_hub.travel_insurance_usage_level = 'adopted', 1, 0) as points_feature_travel_insurance,
        iff(product_hub.background_check_usage_level = 'adopted', 1, 0) as points_feature_background_check,
        iff(product_hub.expenses_usage_level = 'adopted', 1, 0) as points_feature_expenses,
        iff(product_hub.equity_usage_level = 'adopted', 1, 0) as points_feature_equity,
        iff(product_hub.time_off_usage_level = 'adopted', 1, 0) as points_feature_time_off,
        iff(product_hub.custom_field_usage_level = 'adopted', 1, 0) as points_feature_custom_field,
        iff(product_hub.benefits_usage_level = 'adopted', 1, 0) as points_feature_benefits,
        iff(product_hub.misclassification_assessment_usage_level = 'adopted', 1, 0) as points_feature_misclassification_assessment,
        iff(product_hub.deel_ai_usage_level = 'adopted', 1, 0) as points_feature_deel_ai,
        iff(product_hub.peo_autopayroll_usage_level = 'adopted', 1, 0) as points_feature_peo_autopayroll,

        --ENGAGEMENT POINTS
        iff(product_hub.referral_made_usage_level = 'adopted', 1, 0) as points_engagement_referral_made,
        iff(product_hub.referral_closed_usage_level = 'adopted', 1, 0) as points_engagement_referral_closed,
        iff(product_hub.stakeholder_seniority_level_finance_usage_level = 'adopted', 1, 0) as points_engagement_stakeholder_seniority_finance,
        iff(product_hub.stakeholder_seniority_level_hr_usage_level = 'adopted', 1, 0) as points_engagement_stakeholder_seniority_hr,

        --PRODUCT POINTS
        iff(product_hub.active_gp_contracts > 0, 1, 0) as points_product_gp,
        iff(product_hub.active_eor_contracts > 0, 1, 0) as points_product_eor,
        iff(product_hub.active_peo_contracts > 0, 1, 0) as points_product_peo,
        iff(product_hub.active_ic_contracts > 0, 1, 0) as points_product_ic,
        iff(product_hub.active_ic_shielded_contracts > 0, 1, 0) as points_product_ic_shielded,
        iff(product_hub.active_eor_contracts_with_mobility > 0, 1, 0) as points_product_eor_with_mobility,
        iff(product_hub.active_hourly_eor_contracts > 0, 1, 0) as points_product_hourly_eor,
        iff(product_hub.count_entities >= 2, 1, 0) as points_product_org_entities,

        --INTEGRATION POINTS
        iff(product_hub.count_active_ats_integrations > 0, 1, 0) as points_integration_ats,
        iff(product_hub.count_active_bookkeeping_integrations > 0, 1, 0) as points_integration_bookkeeping,
        iff(product_hub.count_active_calendar_integrations > 0, 1, 0) as points_integration_calendar,
        iff(product_hub.count_active_company_communications_integrations > 0, 1, 0) as points_integration_company_communications,
        iff(product_hub.count_active_expense_management_integrations > 0, 1, 0) as points_integration_expense_management,
        iff(product_hub.count_active_hris_integrations > 0, 1, 0) as points_integration_hris,
        iff(product_hub.is_deel_engage_enabled = true, 1, 0) as points_integration_deel_engage,
        iff(product_hub.count_active_sso_integrations > 0, 1, 0) as points_integration_sso,
        iff(product_hub.count_active_equity_integrations > 0, 1, 0) as points_integration_equity,
        iff(product_hub.count_active_time_tracking_integrations > 0, 1, 0) as points_integration_time_tracking,
        iff(product_hub.is_api_integration_adopted = true, 1, 0) as points_integration_api,

        --TOTAL POINTS
        points_feature_workflows
        + points_feature_org_chart
        + points_feature_deel_hr
        + points_feature_roles
        + points_feature_equipment
        + points_feature_autopay
        + points_feature_documents
        + points_feature_travel_insurance
        + points_feature_background_check
        + points_feature_expenses
        + points_feature_equity
        + points_feature_time_off
        + points_feature_custom_field
        + points_feature_benefits
        + points_feature_misclassification_assessment
        + points_feature_deel_ai
        + points_feature_peo_autopayroll as feature_points,

        points_engagement_referral_made
        + points_engagement_referral_closed
        + points_engagement_stakeholder_seniority_finance
        + points_engagement_stakeholder_seniority_hr as engagement_points,

        points_product_gp
        + points_product_eor
        + points_product_peo
        + points_product_ic
        + points_product_ic_shielded
        + points_product_eor_with_mobility
        + points_product_hourly_eor
        + points_product_org_entities as product_points,

        points_integration_ats
        + points_integration_bookkeeping
        + points_integration_calendar
        + points_integration_company_communications
        + points_integration_expense_management
        + points_integration_hris
        + points_integration_deel_engage
        + points_integration_sso
        + points_integration_equity
        + points_integration_time_tracking
        + points_integration_api as integration_points,

        feature_points + product_points + integration_points + engagement_points as total_points,

        case
            when product_hub.account_csm_segment ilike '%scale%' then 8
            when product_hub.account_csm_segment ilike '%l3%' then 8
            when product_hub.account_csm_segment ilike '%l2%' then 10
            when product_hub.account_csm_segment ilike '%l1%' then 12
            when product_hub.account_csm_segment is null then 12
        end as golden_threshold,

        iff(total_points >= golden_threshold, true, false) as is_golden_organization
    from product_hub
)

select *
from csm_scoring
