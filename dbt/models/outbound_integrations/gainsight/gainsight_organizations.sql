-- gainsight_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'gainsight',
    tags = ['gainsight'],
) }}

with source_with_active_flag as (
    select
        *,
        boolor_agg(dbt_valid_to is null) over (partition by organization_id) as has_active_record
    from {{ ref('export__gainsight_organizations_snapshot') }}
),

active_records as (
    select *
    from source_with_active_flag
    where dbt_valid_to is null
),

hard_deletes as (
    select *
    from source_with_active_flag
    where has_active_record = false
    qualify row_number() over (partition by organization_id order by dbt_valid_to desc) = 1
),

unioned_organizations as (

    select
        *,
        null as deleted_at
    from active_records

    union all

    select
        *,
        dbt_valid_to as deleted_at
    from hard_deletes

),

final as (
    select

    -- IDs
        organization_id,
        organization_uuid,
        organization_id::text as organization_id_string,
        deel_it_organization_id,
        sf_account_id,
        slack_channel_id,
        -- Strings
        admin_link,
        organization_name,
        sf_account_name,
        domain,
        financial_poc_full_name,
        financial_poc_email,
        churn_status,
        engage_billing_status,
        engage_apps_active_list,
        active_gp_country_codes_list,
        slack_channel_name,
        enabled_integrations,
        key_client_tier_exception,
        csm_segment,
        csm_name,
        gsc_churn_reason,
        gsc_churn_sub_reason,
        expected_csm_client_segment,
        -- Numbers
        count_eor_overdue_invoices,
        count_deel_it_overdue_invoices,
        -- Misc
        org_age_in_months,
        churn_predicted_probability,
        average_ticket_sentiment,
        count_netx_days_until_payment_due,
        count_gp_entities_milestone_due_today,
        count_gp_entities_milestone_overdue,
        count_gp_entities_submission_milestone_overdue,
        count_gp_entities_approval_milestone_overdue,
        count_gp_entities_payment_receipt_milestone_overdue,
        golden_deel_total_points,
        is_golden_organization,
        nps_score_last30d,
        nps_num_responses_last30d,
        csat_obm_score_last30d,
        csat_obm_num_responses_last30d,
        csat_csm_score_last30d,
        csat_csm_num_responses_last30d,
        weighted_average_csat_csm_obm_last30d,
        csat_l1_support_score_last30d,
        csat_l1_support_num_responses_last30d,
        csat_l2_support_score_last30d,
        csat_l2_support_num_responses_last30d,
        weighted_average_csat_l1_l2_last30d,
        slack_node,
        count_gp_entity_soft_churn,
        count_gp_entity_hard_churn,
        count_entities,
        total_reporting_tool_usage,
        total_dlm_enrolled_items,
        count_active_pwac,
        count_active_non_pwac,
        -- Contracts
        count_contracts_active_total,
        count_contracts_active_eor,
        count_contracts_active_milestone,
        count_contracts_active_fixed,
        count_contracts_active_payg,
        count_contracts_active_shield,
        count_contracts_active_gp,
        count_contracts_active_usp,
        count_contracts_active_hris,
        count_contracts_active_peo,
        count_contracts_active_created_last6m,
        count_contracts_payg_no_work,
        count_contracts_active_w_premium,
        count_terminations_eor_requested_last30d,
        count_terminations_ic_requested_last30d,
        count_terminations_shield_requested_last30d,
        count_terminations_total_requested_last30d,
        count_countries_five_eor,
        count_countries_three_eor,
        max_contracts_active_ic_in_1m_over_lifetime,
        max_contracts_active_eor_in_1m_over_lifetime,
        max_contracts_active_gp_in_1m_over_lifetime,
        max_contracts_active_cor_in_1m_over_lifetime,
        max_contracts_active_peo_in_1m_over_lifetime,
        max_contracts_active_usp_in_1m_over_lifetime,
        -- Revenues
        latest_revenue_saas_diff,
        latest_revenue_saas_change,
        latest_revenue_change,
        last_month_revenue,
        last_month_revenue_saas,
        latest_revenue_saas_3m_diff,
        latest_revenue_saas_3m_change,
        latest_revenue_saas_6m_diff,
        latest_revenue_saas_6m_change,
        last_month_revenue_non_saas,
        total_revenue,
        total_revenue_eor,
        total_revenue_contractor,
        total_revenue_saas,
        total_revenue_shield,
        total_revenue_other,
        mrr,
        mrr_eor,
        mrr_contractor,
        mrr_shield,
        mrr_other,
        total_arr,
        total_arr_saas,
        total_arr_non_saas,
        deel_it_arr_saas,
        total_arr_saas_without_deel_it,
        max_arr_in_usd_in_1m_over_lifetime,
        max_saas_arr_in_usd_in_1m_over_lifetime,
        contractor_arr_saas,
        -- Invoices
        count_days_eor_outstanding,
        count_invoices_eor_outstanding,
        total_amount_usd_invoices_eor_outstanding,
        count_days_peo_outstanding,
        count_invoices_peo_outstanding,
        total_amount_usd_invoices_peo_outstanding,
        count_days_gp_outstanding,
        count_invoices_gp_outstanding,
        total_amount_usd_invoices_gp_outstanding,
        count_days_usp_outstanding,
        count_invoices_usp_outstanding,
        total_amount_usd_invoices_usp_outstanding,
        count_invoices_gp_pending,
        total_amount_usd_invoices_gp_pending,
        count_days_gp_pending,
        count_invoices_ic_pending,
        total_amount_usd_invoices_ic_pending,
        count_days_ic_pending,
        count_days_ic_outstanding,
        count_invoices_ic_outstanding,
        total_amount_usd_invoices_ic_outstanding,

        -- Booleans
        has_early_invoice_processing,
        has_insights_enabled,
        is_global_payroll_enabled,
        is_deel_peo_enabled,
        is_deel_shield_enabled,
        is_deel_hr_adopted,
        is_deel_engage_activated,
        is_deel_it_enabled,
        is_support_enabled,
        is_high_growth_client_3m_based_on_initial_segment,
        is_high_growth_client_6m_based_on_initial_segment,
        is_high_growth_client_12m_based_on_initial_segment,
        is_in_payroll_funding_reminders_list,
        is_mdm_enabled,
        is_host_agent_enabled,
        is_sgp,
        is_churned_end_of_month,
        is_active_start_of_month,
        is_missing_churn_main_reason,
        deel_it_churn_status,
        has_used_rentals,
        is_service_desk_enabled,
        has_byod,
        is_dlm_enrolled,
        has_deel_it_policies_outside_default,
        has_key_logo_admin_tag,
        -- Dates
        min_payment_date,
        max_payment_date,
        max_saas_revenue_date,
        created_date,
        max_discount_ic_end_at,
        min_integration_date,
        max_churn_month,
        deel_hr_first_adoption_date,
        min_invoice_peo_outstanding_date,
        min_invoice_usp_outstanding_date,
        min_invoice_gp_outstanding_date,
        min_invoice_gp_pending_date,
        min_invoice_ic_outstanding_date,
        min_invoice_ic_pending_date,
        first_expected_payroll_funding_date,
        next_expected_payroll_funding_date,
        contract_end_date,
        first_due_date,

        -- Timestamps
        min_invoice_eor_outstanding_at,
        onboarding_completed_at,
        churn_predicted_at,
        performance_enabled_at,
        learning_enabled_at,
        career_enabled_at,

        greatest(coalesce(deleted_at, '1999-9-1'), dbt_valid_from) as updated_at,
        deleted_at
    from unioned_organizations
)

select *
from final
