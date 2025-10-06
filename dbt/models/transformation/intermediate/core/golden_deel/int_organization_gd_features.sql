-- int_organization_gd_features.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['daily', 'product', 'golden_deel'],
) }}


with max_reporting_month as (
    select max(reporting_month) as max_month
    from {{ ref('int_organization_product_features_usage_monthly') }}
),

organizations_with_api_integration as (
    select organization_id
    from {{ ref('int_organization_api_monthly') }}
    -- Applied 2 day lag due to issues with refreshing in the beginning of the month
    where
        reporting_month = date_trunc('month', current_date() - interval '2 day')
        and (is_org_subscribed_to_webhook = true or is_org_actively_using_api = true)
    group by 1
),

organizations_with_total_contracts as (
    select
        organization_id,
        output_metric::int as total_active_contracts,
        is_adopted as has_active_contracts
    from {{ ref('int_organization_product_features_usage_monthly') }}
    where
        true
        and reporting_month = (select max_month from max_reporting_month)
        and feature_name = 'total_contracts'
        and metric_category = 'adoption'
),

organizations_base as (
    select
        o.organization_id,
        o.legal_company_name_clean,
        o.organization_admin_emails,
        o.company_size_segment,
        o.company_segment,
        o.account_csm_segment,
        o.industry,
        o.csm,
        o.csm_journey,
        o.count_entities,
        o.is_deel_engage_enabled,
        o.is_churn as is_organization_churned,
        owtc.total_active_contracts,
        owtc.has_active_contracts,
        iff(owai.organization_id is not null, true, false) as is_api_integration_adopted

    from {{ ref('base_organization') }} as o
        left join organizations_with_total_contracts as owtc on o.organization_id = owtc.organization_id
        left join organizations_with_api_integration as owai on o.organization_id = owai.organization_id
),


-- engagement_stakeholder_seniority_finance
organizations_engagement_stakeholder_seniority_finance as (
    select
        ob.organization_id,
        opud.output_metric as stakeholder_seniority_level_finance,
        pf.adoption_threshold_definition as stakeholder_seniority_level_finance_definition,
        opud.adoption_status as stakeholder_seniority_level_finance_usage_level,
        opud.is_adopted as has_engagement_seniority_level_finance_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'engagement_stakeholder_seniority_finance'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- engagement_stakeholder_seniority_hr
organizations_engagement_stakeholder_seniority_hr as (
    select
        ob.organization_id,
        opud.output_metric as stakeholder_seniority_level_hr,
        pf.adoption_threshold_definition as stakeholder_seniority_level_hr_definition,
        opud.adoption_status as stakeholder_seniority_level_hr_usage_level,
        opud.is_adopted as has_engagement_seniority_level_hr_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'engagement_stakeholder_seniority_hr'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- documents_engagement
organizations_documents_engagement as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_profiles_with_documents,
        coalesce(opud.output_metric, 0) as pct_active_profiles_with_documents,
        pf.adoption_threshold_definition as documents_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as documents_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_documents_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'documents_engagement'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- background_check
organizations_background_check as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_contracts_w_bgc_last_3_contracts,
        pf.adoption_threshold_definition as background_check_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as background_check_usage_level,
        coalesce(opud.is_adopted, false) as has_background_check_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'background_checks'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- contracts_travel_insurance
organizations_contracts_travel_insurance as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_contracts_with_travel_insurance,
        coalesce(opud.output_metric, 0) as pct_active_contracts_with_travel_insurance,
        pf.adoption_threshold_definition as travel_insurance_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as travel_insurance_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_travel_insurance_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'contracts_travel_insurance'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true

),

-- eor_expenses
organizations_eor_expenses as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_contracts_with_expenses,
        coalesce(opud.output_metric, 0) as pct_active_contracts_with_expenses,
        pf.adoption_threshold_definition as expenses_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as expenses_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_expenses_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'eor_expenses'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- equity_grants
organizations_equity_grants as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_contracts_with_equity,
        coalesce(opud.output_metric, 0) as pct_active_contracts_with_equity,
        pf.adoption_threshold_definition as equity_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as equity_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_equity_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'equity_grants'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_hr_time_off
organizations_deel_hr_time_off as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_contracts_with_time_off,
        coalesce(opud.output_metric, 0) as pct_active_contracts_with_time_off,
        pf.adoption_threshold_definition as time_off_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as time_off_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_time_off_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'deel_hr_time_off'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_hr_custom_fields
organizations_deel_hr_custom_fields as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_workers_using_custom_fields_with_value,
        coalesce(opud.output_metric, 0) as pct_active_workers_with_custom_field_value,
        pf.adoption_threshold_definition as custom_field_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as custom_field_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_custom_field_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'deel_hr_custom_fields'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- eor_benefits
organizations_eor_benefits as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_contracts_with_benefits,
        coalesce(opud.output_metric, 0) as pct_active_contracts_with_benefits,
        pf.adoption_threshold_definition as benefits_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as benefits_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_benefits_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'eor_benefits'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- misclassification_assessment
organizations_misclassification_assessment as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_profiles_with_misclassification_assessment,
        coalesce(opud.output_metric, 0) as pct_active_profiles_with_misclassification_assessment,
        pf.adoption_threshold_definition as misclassification_assessment_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as misclassification_assessment_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_misclassification_assessment_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'misclassification_assessment'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_ai
organizations_deel_ai as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as deel_ai_conversations_last_30_days,
        pf.adoption_threshold_definition as deel_ai_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as deel_ai_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_deel_ai_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'deel_ai'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- peo_autopayroll
organizations_peo_autopayroll as (
    select
        ob.organization_id,
        coalesce(opud.is_adopted, false) as is_peo_autopayroll_adopted,
        pf.adoption_threshold_definition as peo_autopayroll_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as peo_autopayroll_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_peo_autopayroll_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'peo_autopayroll'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_hr_workflows_adoption
organizations_deel_hr_workflows as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as total_active_workflows_per_org,
        pf.adoption_threshold_definition as workflows_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as workflows_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_workflows_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'deel_hr_workflows_adoption'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_hr_setup
organizations_deel_hr_setup as (
    select
        ob.organization_id,
        pf.adoption_threshold_definition as deel_hr_threshold_definition,
        coalesce(opud.adoption_status, 'no_engagement') as deel_hr_usage_level,
        coalesce(opud.is_adopted, false) as is_deel_hr_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'engagement'
                and opud.feature_name = 'deel_hr'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_hr_org_structure_adoption
organizations_deel_hr_org_structure_adoption as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as pct_workers_w_org_structure_or_relation_assigned,
        pf.adoption_threshold_definition as org_structure_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as org_structure_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_org_structure_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'deel_hr_org_structure_adoption'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- contracts_provided_equipment
organizations_contracts_provided_equipment as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_contracts_with_equipment,
        coalesce(opud.output_metric, 0) as pct_active_contracts_with_equipment,
        pf.adoption_threshold_definition as equipment_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as equipment_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_equipment_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'contracts_provided_equipment'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- client_payment_autopay
organizations_client_payment_autopay as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as count_clients_payment_autopay,
        pf.adoption_threshold_definition as autopay_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as autopay_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_autopay_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'client_payment_automated_payments'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- roles
organizations_roles as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_profiles_w_non_admin_roles_assigned,
        coalesce(opud.output_metric, 0) as pct_profiles_w_non_admin_roles_assigned,
        pf.adoption_threshold_definition as roles_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as roles_usage_level,
        coalesce(opud.is_adopted, false) as has_feature_roles_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'roles'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- ic_contracts
organizations_ic_contracts as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as active_ic_contracts,
        pf.adoption_threshold_definition as ic_contracts_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as ic_contracts_usage_level,
        coalesce(opud.is_adopted, false) as has_ic_contracts_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'ic_contracts'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- gp_contracts
organizations_gp_contracts as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as active_gp_contracts,
        pf.adoption_threshold_definition as gp_contracts_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as gp_contracts_usage_level,
        coalesce(opud.is_adopted, false) as has_gp_contracts_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'gp_contracts'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- hris_contracts
organizations_hris_contracts as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as active_hris_contracts,
        pf.adoption_threshold_definition as hris_contracts_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as hris_contracts_usage_level,
        coalesce(opud.is_adopted, false) as has_hris_contracts_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'hris_contracts'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),


-- eor_contracts
organizations_eor_contracts as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as active_eor_contracts,
        pf.adoption_threshold_definition as eor_contracts_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as eor_contracts_usage_level,
        coalesce(opud.is_adopted, false) as has_eor_contracts_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'eor_contracts'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- peo_contracts
organizations_peo_contracts as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as active_peo_contracts,
        pf.adoption_threshold_definition as peo_contracts_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as peo_contracts_usage_level,
        coalesce(opud.is_adopted, false) as has_peo_contracts_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'peo_contracts'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- ic_shielded_contracts
organizations_ic_shielded_contracts as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as active_ic_shielded_contracts,
        pf.adoption_threshold_definition as ic_shielded_contracts_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as ic_shielded_contracts_usage_level,
        coalesce(opud.is_adopted, false) as has_ic_shielded_contracts_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'ic_shielded_contracts'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- eor_mobility_contracts
organizations_eor_mobility_contracts as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as active_eor_contracts_with_mobility,
        pf.adoption_threshold_definition as eor_mobility_contracts_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as eor_mobility_contracts_usage_level,
        coalesce(opud.is_adopted, false) as has_eor_mobility_contracts_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'eor_mobility_contracts'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- eor_hourly_contracts
organizations_eor_hourly_contracts as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as active_hourly_eor_contracts,
        coalesce(opud.output_metric, 0) as pct_active_hourly_eor_contracts,
        pf.adoption_threshold_definition as hourly_eor_contracts_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as hourly_eor_contracts_usage_level,
        coalesce(opud.is_adopted, false) as has_hourly_eor_contracts_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'eor_hourly_contracts'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- integrations_ats
organizations_integrations_ats as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_active_ats_integrations,
        coalesce(opud.output_metric, 0) as pct_active_ats_integrations,
        pf.adoption_threshold_definition as integrations_ats_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as integrations_ats_usage_level,
        coalesce(opud.is_adopted, false) as has_integration_ats_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'integrations_ats'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- integrations_accounting
organizations_integrations_accounting as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_active_bookkeeping_integrations,
        coalesce(opud.output_metric, 0) as pct_active_bookkeeping_integrations,
        pf.adoption_threshold_definition as integrations_accounting_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as integrations_accounting_usage_level,
        coalesce(opud.is_adopted, false) as has_integration_accounting_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'integrations_accounting'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- integrations_calendar
organizations_integrations_calendar as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_active_calendar_integrations,
        coalesce(opud.output_metric, 0) as pct_active_calendar_integrations,
        pf.adoption_threshold_definition as integrations_calendar_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as integrations_calendar_usage_level,
        coalesce(opud.is_adopted, false) as has_integration_calendar_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'integrations_calendar'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- integrations_company_communications
organizations_integrations_company_communications as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_active_company_communications_integrations,
        coalesce(opud.output_metric, 0) as pct_active_company_communications_integrations,
        pf.adoption_threshold_definition as company_communications_integrations_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as company_communications_integrations_usage_level,
        coalesce(opud.is_adopted, false) as has_integration_company_communications_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'integrations_company_communications'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- integrations_expense_management
organizations_integrations_expense_management as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_active_expense_management_integrations,
        coalesce(opud.output_metric, 0) as pct_active_expense_management_integrations,
        pf.adoption_threshold_definition as integrations_expense_management_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as integrations_expense_management_usage_level,
        coalesce(opud.is_adopted, false) as has_integration_expense_management_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'integrations_expense_management'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- integrations_hris
organizations_integrations_hris as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_active_hris_integrations,
        coalesce(opud.output_metric, 0) as pct_active_hris_integrations,
        pf.adoption_threshold_definition as integrations_hris_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as integrations_hris_usage_level,
        coalesce(opud.is_adopted, false) as has_integration_hris_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'integrations_hris'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- integrations_sso
organizations_integrations_sso as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_active_sso_integrations,
        coalesce(opud.output_metric, 0) as pct_active_sso_integrations,
        pf.adoption_threshold_definition as sso_integrations_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as sso_integrations_usage_level,
        coalesce(opud.is_adopted, false) as has_sso_integrationso_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'integrations_sso'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- integrations_equity
organizations_integrations_equity as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_active_equity_integrations,
        coalesce(opud.output_metric, 0) as pct_active_equity_integrations,
        pf.adoption_threshold_definition as integrations_equity_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as integrations_equity_usage_level,
        coalesce(opud.is_adopted, false) as has_integration_equity_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'integrations_equity'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- eor_equity_service
organizations_eor_equity_service as (
    select
        ob.organization_id,
        coalesce(opud.input_metric_1, 0) as count_hris_profiles_eor_equity_enabled,
        coalesce(opud.output_metric, 0) as pct_active_hris_profiles_eor_equity_enabled,
        pf.adoption_threshold_definition as eor_equity_service_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as eor_equity_service_usage_level,
        coalesce(opud.is_adopted, false) as has_eor_equity_service_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'eor_equity_service'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- eor_cost_calculator
organizations_eor_cost_calculator as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as is_org_an_eor_cost_calculator_user,
        pf.adoption_threshold_definition as eor_cost_calculator_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as eor_cost_calculator_usage_level,
        coalesce(opud.is_adopted, false) as has_eor_cost_calculator_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'eor_cost_calculator'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_advance
organizations_deel_advance as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as pct_ic_profiles_w_ongoing_approved_advance,
        pf.adoption_threshold_definition as deel_advance_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as deel_advance_usage_level,
        coalesce(opud.is_adopted, false) as has_deel_advance_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'deel_advance'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_hr_custom_reports
organizations_deel_hr_custom_reports as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as count_custom_reports_30d,
        pf.adoption_threshold_definition as deel_hr_custom_reports_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as deel_hr_custom_reports_usage_level,
        coalesce(opud.is_adopted, false) as has_deel_hr_custom_reports_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'deel_hr_custom_reports'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- client_payment_automated_billing
organizations_client_payment_automated_billing as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as pct_orgs_w_autobilling,
        pf.adoption_threshold_definition as client_payment_automated_billing_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as client_payment_automated_billing_usage_level,
        coalesce(opud.is_adopted, false) as has_client_payment_automated_billing_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'client_payment_automated_billing'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- client_payment_prefunding
organizations_client_payment_prefunding as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as pct_orgs_w_prefunded_balance,
        pf.adoption_threshold_definition as client_payment_prefunding_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as client_payment_prefunding_usage_level,
        coalesce(opud.is_adopted, false) as has_client_payment_prefunding_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'client_payment_prefunding'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- gp_expenses
organizations_gp_expenses as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as pct_active_gp_contracts_w_expenses,
        pf.adoption_threshold_definition as gp_expenses_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as gp_expenses_usage_level,
        coalesce(opud.is_adopted, false) as has_gp_expenses_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'gp_expenses'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_it
organizations_deel_it as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as is_deel_it_enabled,
        pf.adoption_threshold_definition as deel_it_threshold_definition,
        coalesce(opud.adoption_status, 'no_enablement') as deel_it_usage_level,
        coalesce(opud.is_adopted, false) as has_deel_it_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'enablement'
                and opud.feature_name = 'deel_it'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
),

-- deel_advocate
organizations_deel_advocate as (
    select
        ob.organization_id,
        coalesce(opud.output_metric, 0) as is_org_deel_advocate,
        pf.adoption_threshold_definition as deel_advocate_threshold_definition,
        coalesce(opud.adoption_status, 'no_adoption') as deel_advocate_usage_level,
        coalesce(opud.is_adopted, false) as has_deel_advocate_adopted
    from organizations_base as ob
        left join {{ ref('int_organization_product_features_usage_monthly') }} as opud
            on
                ob.organization_id = opud.organization_id
                and opud.reporting_month = (select max_month from max_reporting_month)
                and opud.metric_category = 'adoption'
                and opud.feature_name = 'deel_advocate'
        left join {{ ref('int_product_features') }} as pf
            on opud.feature_name = pf.feature_name and pf.is_golden_deel_feature = true
)

select
    ob.*,
    de.* exclude (organization_id),
    sen_finance.* exclude (organization_id),
    sen_hr.* exclude (organization_id),
    bc.* exclude (organization_id),
    ti.* exclude (organization_id),
    eor_exp.* exclude (organization_id),
    eg.* exclude (organization_id),
    hrto.* exclude (organization_id),
    hrcf.* exclude (organization_id),
    eor_ben.* exclude (organization_id),
    misclass.* exclude (organization_id),
    deel_ai.* exclude (organization_id),
    autopayroll.* exclude (organization_id),
    workflows.* exclude (organization_id),
    deel_hr_setup.* exclude (organization_id),
    deel_hr_org_structure_adoption.* exclude (organization_id),
    autopay.* exclude (organization_id),
    ic_contracts.* exclude (organization_id),
    gp_contracts.* exclude (organization_id),
    hris_contracts.* exclude (organization_id),
    eor_contracts.* exclude (organization_id),
    peo_contracts.* exclude (organization_id),
    icsc.* exclude (organization_id),
    eormc.* exclude (organization_id),
    eor_hourly_contracts.* exclude (organization_id),
    integrations_ats.* exclude (organization_id),
    int_accounting.* exclude (organization_id),
    int_calendar.* exclude (organization_id),
    int_company_comm.* exclude (organization_id),
    int_expense_mgt.* exclude (organization_id),
    integrations_hris.* exclude (organization_id),
    integrations_sso.* exclude (organization_id),
    integrations_equity.* exclude (organization_id),
    cpe.* exclude (organization_id),
    org_roles.* exclude (organization_id),
    eor_equity_service.* exclude (organization_id),
    eor_cost_calculator.* exclude (organization_id),
    deel_advance.* exclude (organization_id),
    deel_hr_custom_reports.* exclude (organization_id),
    client_payment_automated_billing.* exclude (organization_id),
    client_payment_prefunding.* exclude (organization_id),
    gp_expenses.* exclude (organization_id),
    deel_it.* exclude (organization_id),
    deel_advocate.* exclude (organization_id)

from organizations_base as ob
    left join organizations_engagement_stakeholder_seniority_finance as sen_finance
        on ob.organization_id = sen_finance.organization_id
    left join organizations_engagement_stakeholder_seniority_hr as sen_hr
        on ob.organization_id = sen_hr.organization_id
    left join organizations_background_check as bc
        on ob.organization_id = bc.organization_id
    left join organizations_documents_engagement as de
        on ob.organization_id = de.organization_id
    left join organizations_contracts_travel_insurance as ti
        on ob.organization_id = ti.organization_id
    left join organizations_eor_expenses as eor_exp
        on ob.organization_id = eor_exp.organization_id
    left join organizations_equity_grants as eg
        on ob.organization_id = eg.organization_id
    left join organizations_deel_hr_time_off as hrto
        on ob.organization_id = hrto.organization_id
    left join organizations_deel_hr_custom_fields as hrcf
        on ob.organization_id = hrcf.organization_id
    left join organizations_eor_benefits as eor_ben
        on ob.organization_id = eor_ben.organization_id
    left join organizations_misclassification_assessment as misclass
        on ob.organization_id = misclass.organization_id
    left join organizations_deel_ai as deel_ai
        on ob.organization_id = deel_ai.organization_id
    left join organizations_peo_autopayroll as autopayroll
        on ob.organization_id = autopayroll.organization_id
    left join organizations_deel_hr_workflows as workflows
        on ob.organization_id = workflows.organization_id
    left join organizations_client_payment_autopay as autopay
        on ob.organization_id = autopay.organization_id
    left join organizations_ic_contracts as ic_contracts
        on ob.organization_id = ic_contracts.organization_id
    left join organizations_gp_contracts as gp_contracts
        on ob.organization_id = gp_contracts.organization_id
    left join organizations_hris_contracts as hris_contracts
        on ob.organization_id = hris_contracts.organization_id
    left join organizations_eor_contracts as eor_contracts
        on ob.organization_id = eor_contracts.organization_id
    left join organizations_peo_contracts as peo_contracts
        on ob.organization_id = peo_contracts.organization_id
    left join organizations_ic_shielded_contracts as icsc
        on ob.organization_id = icsc.organization_id
    left join organizations_eor_mobility_contracts as eormc
        on ob.organization_id = eormc.organization_id
    left join organizations_eor_hourly_contracts as eor_hourly_contracts
        on ob.organization_id = eor_hourly_contracts.organization_id
    left join organizations_integrations_ats as integrations_ats
        on ob.organization_id = integrations_ats.organization_id
    left join organizations_integrations_accounting as int_accounting
        on ob.organization_id = int_accounting.organization_id
    left join organizations_integrations_calendar as int_calendar
        on ob.organization_id = int_calendar.organization_id
    left join organizations_integrations_company_communications as int_company_comm
        on ob.organization_id = int_company_comm.organization_id
    left join organizations_integrations_expense_management as int_expense_mgt
        on ob.organization_id = int_expense_mgt.organization_id
    left join organizations_integrations_hris as integrations_hris
        on ob.organization_id = integrations_hris.organization_id
    left join organizations_integrations_sso as integrations_sso
        on ob.organization_id = integrations_sso.organization_id
    left join organizations_integrations_equity as integrations_equity
        on ob.organization_id = integrations_equity.organization_id
    left join organizations_deel_hr_setup as deel_hr_setup
        on ob.organization_id = deel_hr_setup.organization_id
    left join organizations_deel_hr_org_structure_adoption as deel_hr_org_structure_adoption
        on ob.organization_id = deel_hr_org_structure_adoption.organization_id
    left join organizations_contracts_provided_equipment as cpe
        on ob.organization_id = cpe.organization_id
    left join organizations_roles as org_roles
        on ob.organization_id = org_roles.organization_id
    left join organizations_eor_equity_service as eor_equity_service
        on ob.organization_id = eor_equity_service.organization_id
    left join organizations_eor_cost_calculator as eor_cost_calculator
        on ob.organization_id = eor_cost_calculator.organization_id
    left join organizations_deel_advance as deel_advance
        on ob.organization_id = deel_advance.organization_id
    left join organizations_deel_hr_custom_reports as deel_hr_custom_reports
        on ob.organization_id = deel_hr_custom_reports.organization_id
    left join organizations_client_payment_automated_billing as client_payment_automated_billing
        on ob.organization_id = client_payment_automated_billing.organization_id
    left join organizations_client_payment_prefunding as client_payment_prefunding
        on ob.organization_id = client_payment_prefunding.organization_id
    left join organizations_gp_expenses as gp_expenses
        on ob.organization_id = gp_expenses.organization_id
    left join organizations_deel_it as deel_it
        on ob.organization_id = deel_it.organization_id
    left join organizations_deel_advocate as deel_advocate
        on ob.organization_id = deel_advocate.organization_id

