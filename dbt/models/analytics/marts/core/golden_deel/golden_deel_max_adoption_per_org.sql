-- golden_deel_max_adoption_per_org.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['golden_deel'],
) }}


with final as (
    select
        gdh.organization_id,
        max(coalesce(gdh.total_points, 0)) as max_total_points,
        max(coalesce(gdh.points_feature_workflows, 0)) as max_points_feature_workflows,
        max(coalesce(gdh.points_deel_hr_org_structure, 0)) as max_points_deel_hr_org_structure,
        max(coalesce(gdh.points_feature_deel_hr, 0)) as max_points_feature_deel_hr,
        max(coalesce(gdh.points_feature_roles, 0)) as max_points_feature_roles,
        max(coalesce(gdh.points_feature_equipment, 0)) as max_points_feature_equipment,
        max(coalesce(gdh.points_feature_autopay, 0)) as max_points_feature_autopay,
        max(coalesce(gdh.points_feature_documents, 0)) as max_points_feature_documents,
        max(coalesce(gdh.points_feature_travel_insurance, 0)) as max_points_feature_travel_insurance,
        max(coalesce(gdh.points_feature_background_check, 0)) as max_points_feature_background_check,
        max(coalesce(gdh.points_feature_expenses, 0)) as max_points_feature_expenses,
        max(coalesce(gdh.points_feature_equity, 0)) as max_points_feature_equity,
        max(coalesce(gdh.points_feature_time_off, 0)) as max_points_feature_time_off,
        max(coalesce(gdh.points_feature_custom_field, 0)) as max_points_feature_custom_field,
        max(coalesce(gdh.points_feature_benefits, 0)) as max_points_feature_benefits,
        max(coalesce(gdh.points_feature_misclassification_assessment, 0)) as max_points_feature_misclassification_assessment,
        max(coalesce(gdh.points_feature_deel_ai, 0)) as max_points_feature_deel_ai,
        max(coalesce(gdh.points_feature_peo_autopayroll, 0)) as max_points_feature_peo_autopayroll,
        max(coalesce(gdh.points_eor_equity_service, 0)) as max_points_eor_equity_service,
        --         max(coalesce(gdh.points_eor_cost_calculator, 0)) as max_points_eor_cost_calculator,
        --         max(coalesce(gdh.points_deel_advance, 0)) as max_points_deel_advance,
        --         max(coalesce(gdh.points_deel_hr_custom_reports, 0)) as max_points_deel_hr_custom_reports,
        --         max(coalesce(gdh.points_client_payment_automated_billing, 0)) as max_points_client_payment_automated_billing,
        --         max(coalesce(gdh.points_client_payment_prefunding, 0)) as max_points_client_payment_prefunding,
        --         max(coalesce(gdh.points_gp_expenses, 0)) as max_points_gp_expenses,

        max(coalesce(gdh.points_engagement_stakeholder_seniority_finance, 0)) as max_points_engagement_stakeholder_seniority_finance,
        max(coalesce(gdh.points_engagement_stakeholder_seniority_hr, 0)) as max_points_engagement_stakeholder_seniority_hr,

        max(coalesce(gdh.points_product_gp, 0)) as max_points_product_gp,
        max(coalesce(gdh.points_product_eor, 0)) as max_points_product_eor,
        max(coalesce(gdh.points_product_peo, 0)) as max_points_product_peo,
        max(coalesce(gdh.points_product_ic, 0)) as max_points_product_ic,
        max(coalesce(gdh.points_product_ic_shielded, 0)) as max_points_product_ic_shielded,
        max(coalesce(gdh.points_product_eor_with_mobility, 0)) as max_points_product_eor_with_mobility,
        max(coalesce(gdh.points_product_hourly_eor, 0)) as max_points_product_hourly_eor,
        max(coalesce(gdh.points_product_org_entities, 0)) as max_points_product_org_entities,

        max(coalesce(gdh.points_integration_ats, 0)) as max_points_integration_ats,
        max(coalesce(gdh.points_integration_bookkeeping, 0)) as max_points_integration_bookkeeping,
        max(coalesce(gdh.points_integration_calendar, 0)) as max_points_integration_calendar,
        max(coalesce(gdh.points_integration_company_communications, 0)) as max_points_integration_company_communications,
        max(coalesce(gdh.points_integration_expense_management, 0)) as max_points_integration_expense_management,
        max(coalesce(gdh.points_integration_hris, 0)) as max_points_integration_hris,
        max(coalesce(gdh.points_integration_deel_engage, 0)) as max_points_integration_deel_engage,
        max(coalesce(gdh.points_integration_sso, 0)) as max_points_integration_sso,
        max(coalesce(gdh.points_integration_equity, 0)) as max_points_integration_equity,
        max(coalesce(gdh.points_integration_api, 0)) as max_points_integration_api,

        max(coalesce(gdh.feature_points, 0)) as max_feature_points,
        max(coalesce(gdh.product_points, 0)) as max_product_points,
        max(coalesce(gdh.integration_points, 0)) as max_integration_points,
        max(coalesce(gdh.engagement_points, 0)) as max_engagement_points,

        -- first adoption dates
        min(case when gdh.deel_hr_usage_level = 'adopted' and gd.deel_hr_usage_level = 'adopted' then gdh.observed_date::date end)
            as deel_hr_first_adoption_date


    from {{ ref('int_golden_deel_history_deduped') }} as gdh
        left join {{ ref('int_golden_deel') }} as gd on gdh.organization_id = gd.organization_id
    where
        gdh.observed_date >= '2023-11-20'
        and (gdh.is_organization_churned = false or gdh.is_organization_churned is null) -- org wasn't churned throughout Golden Deel existence
        and gdh.total_active_contracts > 0  -- org had at least 1 active contract throughout Golden Deel existence
    group by 1
)

select * from final
