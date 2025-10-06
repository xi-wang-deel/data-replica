-- fact_cs_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
  )
}}

with cs_base as (
    select *
    from {{ ref('int_cs_base') }}
),

engagement_metrics as (
    select *
    from {{ ref('int_engagement_score') }}
),

tech_stack_daily as (
    select *
    from {{ ref('int_tech_stack_score') }}
),

tech_stack_current as (
    select *
    from {{ ref('cs_tech_stack_current') }}
),

final as (
    select
        -- PK
        cb.date_org_id as unique_key,
        -- IDs
        cb.organization_id,
        cb.account_id,
        cb.account_csm_id,
        em.account_csm_id_end_last_quarter,
        -- Strings
        em.csm_journey,
        em.csm_segment,
        em.churned_reason,
        em.churned_sub_reason,
        em.client_engagement_status,
        em.account_csm_email,
        em.account_csm_job_title,
        em.cs_role,
        em.saas_primary_product_codes_m0,
        em.csm_engagement_framework_status,
        em.csm_engagement_framework_status_end_last_quarter,
        em.csm_client_segment_end_last_quarter,
        em.account_csm_job_title_end_last_quarter,
        em.engagement_score_target_level,
        tsd.hris_provider_main,
        tsd.hris_provider_other,
        tsd.hris_provider_final,
        tsd.hris_provider_final_clean,
        tsd.hris_provider_final_clean_simplified,
        tsd.hris_provider_final_clean_aggregated,
        tsd.hris_provider_risk_level,
        tsd.contractor_eor_provider,
        tsd.contractor_eor_provider_final,
        tsd.contractor_eor_provider_final_clean,
        tsd.contractor_eor_provider_final_clean_simplified,
        tsd.contractor_eor_provider_final_clean_aggregated,
        tsd.contractor_eor_provider_risk_level,
        tsd.global_payroll_provider_main,
        tsd.global_payroll_provider_other,
        tsd.global_payroll_provider_final,
        tsd.global_payroll_provider_final_clean,
        tsd.global_payroll_provider_final_clean_simplified,
        tsd.global_payroll_provider_final_clean_aggregated,
        tsd.global_payroll_provider_risk_level,
        tsd.domestic_payroll_provider_main,
        tsd.domestic_payroll_provider_other,
        tsd.domestic_payroll_provider_final,
        tsd.domestic_payroll_provider_final_clean,
        tsd.domestic_payroll_provider_final_clean_simplified,
        tsd.domestic_payroll_provider_final_clean_aggregated,
        tsd.domestic_payroll_provider_risk_level,
        tsd.applicant_tracking_provider,
        tsd.applicant_tracking_provider_final,
        tsd.applicant_tracking_provider_final_clean,
        tsd.applicant_tracking_provider_final_clean_simplified,
        tsd.applicant_tracking_provider_final_clean_aggregated,
        tsd.applicant_tracking_provider_risk_level,
        tsd.risk_level_final,
        -- Numerics
        em.engagement_window_length,
        em.days_since_last_activity,
        em.days_since_last_non_email_activity,
        em.csm_engagement_framework_score,
        em.target_baseline_csm_engagement_framework_score,
        em.total_golden_points,
        em.total_points_to_golden,
        em.saas_revenue_growth_in_window,
        em.num_saas_primary_products_added,
        tsc.days_since_last_hris_provider_update,
        tsc.days_since_last_contractor_eor_provider_update,
        tsc.days_since_last_global_payroll_provider_update,
        tsc.days_since_last_domestic_payroll_provider_update,
        tsc.days_since_last_applicant_tracking_provider_update,
        tsd.tech_stack_completion,
        tsd.data_score,
        tsd.fields_with_high_risk_competitor,
        tsd.risk_score,
        tsd.consolidation_score,
        tsd.tech_stack_score,
        -- Booleans
        em.is_first_date_reporting_quarter,
        em.is_almost_disengaged,
        em.is_disengaged,
        em.is_low_engagement,
        em.is_high_engagement,
        em.is_golden_organization,
        em.has_slack_channel,
        em.is_escalations_only,
        em.is_csm_scaled_pooled,
        em.was_csm_scaled_pooled_end_last_quarter,
        em.has_new_saas_primary_product_added,
        em.has_saas_expansion,
        em.has_order_form,
        em.is_active_in_month,
        em.was_active_end_last_quarter,
        em.is_included_in_portfolio,
        em.was_included_in_portfolio_end_last_quarter,
        em.is_included_in_report,
        em.is_csm_first_assigned_in_quarter,
        em.is_csm_reassigned_in_quarter,
        em.is_csm_new_joiner_in_quarter,
        tsd.is_hris_provider_known,
        tsd.is_hris_provider_high_risk_competitor,
        tsd.is_hris_provider_deel,
        tsd.is_contractor_eor_provider_known,
        tsd.is_contractor_eor_provider_high_risk_competitor,
        tsd.is_contractor_eor_provider_deel,
        tsd.is_global_payroll_provider_known,
        tsd.is_global_payroll_provider_high_risk_competitor,
        tsd.is_global_payroll_provider_deel,
        tsd.is_domestic_payroll_provider_known,
        tsd.is_domestic_payroll_provider_high_risk_competitor,
        tsd.is_domestic_payroll_provider_deel,
        tsd.is_applicant_tracking_provider_known,
        tsd.is_applicant_tracking_provider_high_risk_competitor,
        tsd.is_applicant_tracking_provider_deel,
        tsd.has_high_risk_competitor,
        tsd.has_deel,
        tsc.is_last_hris_provider_update_more_than_6_months_old_or_missing,
        tsc.is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing,
        tsc.is_last_global_payroll_provider_update_more_than_6_months_old_or_missing,
        tsc.is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing,
        tsc.is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing,
        tsc.has_any_field_more_than_6_months_old_or_missing,
        tsc.has_all_fields_less_than_6_months_old,
        -- Dates
        em.reporting_date,
        em.first_date_reporting_quarter,
        em.date_end_last_quarter,
        em.last_activity_date,
        em.last_non_email_activity_date,
        em.latest_order_form_end_date,
        tsc.last_hris_provider_update,
        tsc.last_contractor_eor_provider_update,
        tsc.last_global_payroll_provider_update,
        tsc.last_domestic_payroll_provider_update,
        tsc.last_applicant_tracking_provider_update
    from cs_base as cb
        left join engagement_metrics as em
            on cb.date_org_id = em.unique_key
        left join tech_stack_daily as tsd
            on cb.date_org_id = tsd.unique_key
        left join tech_stack_current as tsc
            on cb.organization_id = tsc.organization_id
)

select *
from final
