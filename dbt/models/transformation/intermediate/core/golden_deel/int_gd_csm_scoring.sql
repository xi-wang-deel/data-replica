-- int_gd_csm_scoring

{{ config(
    materialized = 'view',
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['golden_deel'],
) }}

with product_hub as (
    select *
    from {{ ref('int_organization_gd_features') }}
),

csm_scoring as (
    select
        product_hub.organization_id,
        --FEATURE POINTS
        iff(product_hub.workflows_usage_level = 'adopted', 1, 0) as points_feature_workflows,
        iff(product_hub.deel_hr_usage_level = 'engaged', 2, 0) as points_feature_deel_hr,
        iff(product_hub.roles_usage_level = 'adopted', 1, 0) as points_feature_roles,
        iff(product_hub.equipment_usage_level = 'adopted', 1, 0) as points_feature_equipment,
        iff(product_hub.autopay_usage_level = 'adopted', 2, 0) as points_feature_autopay,
        iff(product_hub.documents_usage_level = 'adopted', 1, 0) as points_feature_documents,
        iff(product_hub.travel_insurance_usage_level = 'adopted', 1, 0) as points_feature_travel_insurance,
        iff(product_hub.background_check_usage_level = 'adopted', 2, 0) as points_feature_background_check,
        iff(product_hub.expenses_usage_level = 'adopted', 1, 0) as points_feature_expenses,
        iff(product_hub.equity_usage_level = 'adopted', 1, 0) as points_feature_equity,
        iff(product_hub.time_off_usage_level = 'adopted', 2, 0) as points_feature_time_off,
        iff(product_hub.custom_field_usage_level = 'adopted', 1, 0) as points_feature_custom_field,
        iff(product_hub.benefits_usage_level = 'adopted', 2, 0) as points_feature_benefits,
        iff(product_hub.misclassification_assessment_usage_level = 'adopted', 2, 0) as points_feature_misclassification_assessment,
        iff(product_hub.deel_ai_usage_level = 'adopted', 2, 0) as points_feature_deel_ai,
        iff(product_hub.peo_autopayroll_usage_level = 'adopted', 1, 0) as points_feature_peo_autopayroll,
        iff(product_hub.eor_equity_service_usage_level = 'adopted', 1, 0) as points_eor_equity_service,
        iff(product_hub.eor_cost_calculator_usage_level = 'adopted', 1, 0) as points_eor_cost_calculator,
        iff(product_hub.deel_advance_usage_level = 'adopted', 1, 0) as points_deel_advance,
        iff(product_hub.deel_hr_custom_reports_usage_level = 'adopted', 1, 0) as points_deel_hr_custom_reports,
        iff(product_hub.org_structure_usage_level = 'adopted', 2, 0) as points_deel_hr_org_structure,
        iff(product_hub.client_payment_automated_billing_usage_level = 'adopted', 1, 0) as points_client_payment_automated_billing,
        iff(product_hub.client_payment_prefunding_usage_level = 'adopted', 1, 0) as points_client_payment_prefunding,
        iff(product_hub.gp_expenses_usage_level = 'adopted', 1, 0) as points_gp_expenses,
        iff(product_hub.deel_advocate_usage_level = 'adopted', 1, 0) as points_deel_advocate,

        --ENGAGEMENT POINTS
        iff(product_hub.stakeholder_seniority_level_finance_usage_level = 'adopted', 1, 0) as points_engagement_stakeholder_seniority_finance,
        iff(product_hub.stakeholder_seniority_level_hr_usage_level = 'adopted', 1, 0) as points_engagement_stakeholder_seniority_hr,

        --PRODUCT POINTS
        iff(product_hub.gp_contracts_usage_level = 'adopted', 2, 0) as points_product_gp,
        iff(product_hub.eor_contracts_usage_level = 'adopted', 1, 0) as points_product_eor,
        iff(product_hub.peo_contracts_usage_level = 'adopted', 1, 0) as points_product_peo,
        iff(product_hub.ic_contracts_usage_level = 'adopted', 1, 0) as points_product_ic,
        iff(product_hub.ic_shielded_contracts_usage_level = 'adopted', 1, 0) as points_product_ic_shielded,
        iff(product_hub.eor_mobility_contracts_usage_level = 'adopted', 1, 0) as points_product_eor_with_mobility,
        iff(product_hub.hourly_eor_contracts_usage_level = 'adopted', 1, 0) as points_product_hourly_eor,
        iff(product_hub.count_entities >= 2, 1, 0) as points_product_org_entities,
        iff(product_hub.deel_it_usage_level = 'enabled', 1, 0) as points_product_deel_it,

        --INTEGRATION POINTS
        iff(product_hub.integrations_ats_usage_level = 'adopted', 1, 0) as points_integration_ats,
        iff(product_hub.integrations_accounting_usage_level = 'adopted', 2, 0) as points_integration_bookkeeping,
        iff(product_hub.integrations_calendar_usage_level = 'adopted', 1, 0) as points_integration_calendar,
        iff(product_hub.company_communications_integrations_usage_level = 'adopted', 1, 0) as points_integration_company_communications,
        iff(product_hub.integrations_expense_management_usage_level = 'adopted', 1, 0) as points_integration_expense_management,
        iff(product_hub.integrations_hris_usage_level = 'adopted', 1, 0) as points_integration_hris,
        iff(product_hub.is_deel_engage_enabled = true, 1, 0) as points_integration_deel_engage,
        iff(product_hub.sso_integrations_usage_level = 'adopted', 1, 0) as points_integration_sso,
        iff(product_hub.integrations_equity_usage_level = 'adopted', 1, 0) as points_integration_equity,
        iff(product_hub.is_api_integration_adopted = true, 1, 0) as points_integration_api,

        --RETENTION BUNDLES POINTS
        iff(
            product_hub.eor_contracts_usage_level = 'adopted'
            and product_hub.deel_ai_usage_level = 'adopted'
            and product_hub.benefits_usage_level = 'adopted'
            and product_hub.expenses_usage_level = 'adopted'
            and product_hub.time_off_usage_level = 'adopted'
            and product_hub.org_structure_usage_level = 'adopted',
            1,
            0
        ) as points_eor_bundle,
        iff(
            product_hub.ic_contracts_usage_level = 'adopted'
            and product_hub.deel_ai_usage_level = 'adopted'
            and product_hub.time_off_usage_level = 'adopted'
            and product_hub.org_structure_usage_level = 'adopted'
            and product_hub.deel_hr_usage_level = 'engaged',
            1,
            0
        ) as points_ic_bundle,
        iff(
            product_hub.deel_hr_usage_level = 'engaged'
            and product_hub.time_off_usage_level = 'adopted'
            and product_hub.org_structure_usage_level = 'adopted'
            and product_hub.custom_field_usage_level = 'adopted',
            1,
            0
        ) as points_deelhr_bundle,

        --TOTAL POINTS
        points_feature_workflows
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
        + points_feature_peo_autopayroll
        + points_eor_equity_service
        + points_eor_cost_calculator
        + points_deel_advance
        + points_deel_hr_custom_reports
        + points_deel_hr_org_structure
        + points_client_payment_automated_billing
        + points_client_payment_prefunding
        + points_gp_expenses
        + points_deel_advocate as feature_points,

        points_engagement_stakeholder_seniority_finance
        + points_engagement_stakeholder_seniority_hr as engagement_points,

        points_product_gp
        + points_product_eor
        + points_product_peo
        + points_product_ic
        + points_product_ic_shielded
        + points_product_eor_with_mobility
        + points_product_hourly_eor
        + points_product_org_entities
        + points_product_deel_it as product_points,

        points_integration_ats
        + points_integration_bookkeeping
        + points_integration_calendar
        + points_integration_company_communications
        + points_integration_expense_management
        + points_integration_hris
        + points_integration_deel_engage
        + points_integration_sso
        + points_integration_equity
        + points_integration_api as integration_points,

        points_eor_bundle
        + points_ic_bundle
        + points_deelhr_bundle as bundle_points,

        feature_points + product_points + integration_points + engagement_points + bundle_points as total_points,

        case
            when product_hub.account_csm_segment ilike '%scale%' then 11
            when product_hub.account_csm_segment ilike '%l3%' then 11
            when product_hub.account_csm_segment ilike '%l2%' then 14
            when product_hub.account_csm_segment ilike '%l1%' then 17
            when product_hub.account_csm_segment is null then 17
        end as golden_threshold,

        iff(total_points >= golden_threshold, true, false) as is_golden_organization
    from product_hub
)

select *
from csm_scoring
