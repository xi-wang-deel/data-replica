-- dim_organization.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform'],
) }}

--------- Revenue CTEs ---------------
--fake: revenue generated only in one month, lower than $10, from domains listed by Shuo
with fake_org_definition as ( -- todo: check if this field is still utilized and required by the business, if yes more to transformation
    select
        fact_revenues_base.organization_id,
        count(distinct to_char(fact_revenues_base.revenue_date, 'YYYY-MM')) as unique_revenue_months,
        sum(fact_revenues_base.revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues_base') }} as fact_revenues_base
        left join {{ ref('dim_profile') }} as dim_profile
            on
                fact_revenues_base.profile_id = dim_profile.profile_id
                and dim_profile.domain in ('gmail', 'hotmail', 'me', 'yahoo', 'qq', 'outlook', 'live')
    where
        dim_profile.profile_id is not null
    group by 1
    having
        sum(fact_revenues_base.revenue_in_usd) < 10
        and count(distinct to_char(fact_revenues_base.revenue_date, 'YYYY-MM')) = 1
),

-- TODO: delete lines after new NavBar release EoQ2 2024
----
top_nav_orgs as (
    select distinct organization_id
    from {{ ref('top_nav_orgs_20240313') }}
),

amplitude_orgs as (
    select distinct organization_id
    from {{ ref('int_amplitude_events') }}
    where
        feature = 'Navigation - New'
        and event_at >= '2024-02-01'
),
----

organization_saas_revenue_latest_6months as ( -- saas revenue in usd generated in past 6 months requested by Shuo
    select
        organization_id,
        round(sum(saas_revenue_in_usd), 2) as saas_revenue_latest_6months
    from {{ ref('int_organization_revenues_monthly') }}
    where
        month_date >= date_trunc(month, current_date) - interval '6 Month'
        and month_date < date_trunc(month, current_date)
    group by 1
),

organization_revenues_monthly_previous as ( -- pull in previous month for comparison revenue values
    select *
    from {{ ref('int_organization_revenues_monthly') }}
    where month_date = date_trunc(month, current_date) - interval '1 Month'
),

organization_revenues_monthly_current as ( -- pull in latest month for running total revenues
    select *
    from {{ ref('int_organization_revenues_monthly') }}
    where is_latest_month = true
),

--------- Contract CTEs ---------------
contracts_input as (
    select
        fact_contracts.organization_id,
        count_if(fact_contracts.contract_type = 'eor' and fact_contracts.status in ('in_progress', 'processing_payment'))
            as eor_contracts_count,
        count_if(fact_contracts.contract_type = 'eor' and fact_eor_contracts.is_healthcare_benefit_offered = true)
            as eor_contracts_healthcare_offered_count,
        count_if(
            fact_contracts.contract_type not in ('eor', 'employee')
            and fact_contracts.status in ('in_progress', 'processing_payment')
        ) as noneor_contracts_count,
        count_if(fact_contracts.contract_type = 'eor') as total_eor_contracts_ever,
        count_if(fact_contracts.eor_has_work_visa = true) as total_contracts_ever_w_work_visa,
        count_if(fact_contracts.has_background_check = true) as total_contracts_ever_w_bgc,
        min(fact_contracts.first_revenue_date) as first_revenue_date,
        count(*) as total_contracts_ever
    from
        {{ ref('int_contracts') }} as fact_contracts
        left join {{ ref('dim_eor_contracts') }} as fact_eor_contracts
            on fact_contracts.contract_id = fact_eor_contracts.contract_id
    where
        fact_contracts.organization_id is not null
        and fact_contracts.contract_type not in ('commission', 'employee', 'unknown')
    group by 1
),

active_contract_stats as (
    select
        aca.organization_id,
        count(distinct aca.contract_id) as count_total_contracts_active,
        count(distinct iff(aca.contract_type_main = 'eor', aca.contract_oid, null)) as count_eor_contracts_active,
        count(distinct iff(aca.contract_type_group = 'milestone', aca.contract_oid, null)) as count_milestone_contracts_active,
        count(distinct iff(aca.contract_type_group = 'fixed', aca.contract_oid, null)) as count_fixed_contracts_active,
        count(distinct iff(aca.contract_type_group = 'payg', aca.contract_oid, null)) as count_payg_contracts_active,
        count(
            distinct iff(aca.contract_type_main = 'ic' and aca.is_shielded = true, aca.contract_oid, null)
        ) as count_shielded_contracts_active,
        count(distinct iff(aca.contract_type_group = 'hris', aca.contract_oid, null)) as count_hris_contracts_active,
        count(distinct iff(aca.contract_type_group = 'gp', aca.contract_oid, null)) as count_gp_contracts_active,
        count(distinct iff(aca.contract_type_group = 'peo', aca.contract_oid, null)) as count_peo_contracts_active,
        count(distinct iff(fc.eor_has_work_visa = true, aca.contract_oid, null)) as count_total_contracts_active_w_work_visa,
        count(distinct iff(fc.ic_is_premium_active = true, aca.contract_oid, null)) as count_total_contracts_active_w_premium,
        count(distinct iff(fec.has_mobility_management_fee_revenue = true, aca.contract_oid, null)) as count_eor_contracts_active_with_mobility,
        count(distinct iff(fc.contract_type = 'eor' and fc.is_hourly_compensation, aca.contract_oid, null))
            as count_hourly_eor_contracts_active,
        count(distinct iff(aca.is_usp_embedded_contract = true, aca.contract_oid, null)) as count_usp_contracts_active,
        count(distinct iff(aca.contract_type_group = 'hris' and not hp.is_app_experience_lightweight, aca.contract_oid, null)
        ) as count_hris_not_lw_contracts_active
    from
        {{ ref('int_contract_activity_daily') }} as aca
        inner join {{ ref('int_contracts') }} as fc
            on aca.contract_oid = fc.contract_oid
        left join {{ ref('dim_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
        left join {{ ref('int_hris_profiles') }} as hp
            on fc.hris_profile_id = hp.hris_profile_id
    where
        to_char(aca.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and aca.is_month_last_day_or_now = 1
        and aca.is_active_on_date = true
    group by 1
),

count_contract_by_country as (
    select
        organization_id,
        contract_country as country,
        count(*) as contracts_active
    from {{ ref('int_contracts') }}
    where
        true
        and is_active_now = true
        and contract_type = 'eor'
    group by 1, 2
),

count_country_eor_by_org as (
    select
        organization_id,
        count(distinct iff(contracts_active >= 5, country, null)) as count_countries_five_eor,
        count(distinct country) as count_countries_three_eor
    from count_contract_by_country
    where contracts_active >= 3 -- min value needed for output
    group by 1
),

--------- Onboarding CTE -----------------
organization_onboarding as (
    select
        organization_id,
        setup_basic_completed_at::timestamp_ntz as onboarding_completed_at,
        is_setup_basic_completed as is_onboarding_completed
    from {{ ref('dim_signup_and_onboarding_organizations') }}
),

--------- Integration CTEs ---------------
connected_integrations as (
    select
        organization_id,
        min(integration_activated_at)::date as min_integration_date,
        min(iff(integration_deleted_at is null, integration_created_at, null)) as min_not_deleted_integration_installed_at,
        min(iff(integration_deleted_at is null, integration_activated_at, null)) as min_not_deleted_integration_activated_at,
        max(integration_deleted_at) as max_integration_deleted_at,
        max(iff(integration_deleted_at is not null, integration_activated_at, null)) as max_deleted_integration_activated_at,
        count(distinct integration_id) as ever_integrations_count,
        count(distinct iff(integration_deleted_at is null, integration_id, null)) as integrations_count,
        count(distinct iff(integration_activated_at is not null, integration_id, null)) as ever_integrations_activated_count,
        count(distinct iff(integration_activated_at is not null and integration_category = 'hris', integration_id, null))
            as ever_hris_integrations_activated_count,
        count(distinct iff(integration_activated_at is not null and integration_deleted_at is null, integration_id, null))
            as integrations_activated_count,
        count(
            distinct iff(
                integration_activated_at is not null and integration_deleted_at is null and integration_category = 'hris', integration_id, null
            )
        )
            as hris_integrations_activated_count,
        ever_integrations_count > 0 as ever_had_integration,
        integrations_count > 0 as has_integration,
        ever_integrations_activated_count > 0 as ever_had_active_integration,
        ever_hris_integrations_activated_count > 0 as ever_had_active_hris_integration,
        integrations_activated_count > 0 as has_active_integration,
        hris_integrations_activated_count > 0 as has_active_hris_integration
    from {{ ref('fact_integrations') }}
    where integration_built_by = 'deel'
    group by 1
),

--------- MISC CTEs -------------
org_ic_discount_end_dates as ( -- latest IC discount end date per org
    select
        organization_id,
        max(trial_end_at)::date as max_discount_ic_end_at
    from {{ ref('fact_saas_fees') }}
    where type = 'per_contract'
    group by 1
),

org_ent_nam as (
    select distinct organization_id
    from
        {{ ref('stg_deel_public__legal_entities') }}
    where
        country_code in ('US', 'CA')
),

-- Number of workers that are equity eligible
equity_eligible_workers as (
    select
        organization_id,
        count(distinct hris_profile_id) as count_profiles_eligible_for_equity
    from {{ ref('int_hris_profiles') }}
    where is_hris_profile_equity_eligible = true
    group by 1
),

--------- Payroll and Payment Milestones -------------
payroll_payment_milestones as (
    select
        pc.organization_id,
        count(distinct iff(pc.has_milestone_due_today = true and ent.is_payroll_entity_setting_active, pc.payroll_legal_entity_id, null))
            as count_gp_entities_milestone_due_today,
        count(distinct iff(pc.has_milestone_overdue = true and ent.is_payroll_entity_setting_active, pc.payroll_legal_entity_id, null))
            as count_gp_entities_milestone_overdue,
        count(distinct iff(pc.has_submission_milestone_overdue = true and ent.is_payroll_entity_setting_active, pc.payroll_legal_entity_id, null))
            as count_gp_entities_submission_milestone_overdue,
        count(distinct iff(pc.has_approval_milestone_overdue = true and ent.is_payroll_entity_setting_active, pc.payroll_legal_entity_id, null))
            as count_gp_entities_approval_milestone_overdue,
        count(distinct iff(pc.has_payment_milestone_overdue = true and ent.is_payroll_entity_setting_active, pc.payroll_legal_entity_id, null))
            as count_gp_entities_payment_receipt_milestone_overdue
    from {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('dim_gp_entities') }} as ent
            on pc.payroll_legal_entity_id = ent.payroll_legal_entity_id
    where pc.experience_type = 'GP'
    group by 1
),

ic_org_settings as (
    select * from {{ ref('stg_deel_public__ic_organization_settings') }}
),

eor_org_settings as (
    select *
    from {{ ref('stg_deel_eor_experience__organization_settings') }}
),

gp_entities as ( -- get a list of the active gp country codes
    select
        organization_id,
        listagg(distinct country_code, '; ') as active_gp_country_codes_list -- semicolon-delimited format is relevant for Gainsight to ingest properly from external sources
    from {{ ref('dim_gp_entities') }}
    where is_payroll_entity_active = true
    group by 1
),

organization_payable_metric as (
    select distinct
        organization_id,
        coalesce(is_organization_payable_monthly = true, false) as was_organization_payable_last_month
    from {{ ref('int_organization_payables_monthly') }}
    where
        reporting_month = date_trunc(month, current_date)::date - interval '1 month'
        and is_organization_payable_monthly = true
        and organization_id != 'no_organization_attributed'
),

--------- Order Forms -------------
order_forms as (
    select
        organization_id,
        min(signed_date) as first_order_form_signed_date,
        max(signed_date) as last_order_form_signed_date,
        min(order_form_start_date) as first_order_form_start_date,
        max(order_form_end_date) as last_order_form_end_date,
        boolor_agg(is_active_order_form) as has_active_order_form,
        boolor_agg(is_active_or_signed_order_form) as has_active_or_signed_order_form
    from {{ ref('int_order_forms') }}
    group by 1
),

churn_reason as (
    select
        organization_id,
        min_by(churned_reason, last_churn_month) as churned_reason,
        min_by(churned_sub_reason, last_churn_month) as churned_sub_reason
    from {{ ref('int_gs_company_history') }}
    where
        last_churn_month is not null
        and (churned_reason is not null or churned_sub_reason is not null)
    group by 1
),

final as (
    select distinct

        -- IDs
        base_organization.organization_id,
        base_organization.organization_uuid,
        base_organization.account_id,
        base_organization.creator_profile_id,
        base_organization.owner_id,
        base_organization.csm_id,
        base_organization.sdr_owner_id,
        base_organization.sf_onboarding_manager_id, -- OBM field CS
        base_organization.sf_main_poc_id,
        base_organization.organization_payment_terms_id,
        base_organization.slack_channel_id,
        base_organization.deel_it_agreement_id,
        base_organization.deel_it_activated_by_id,
        base_organization.peo_hrx_manager_id,
        base_organization.deel_it_sdr_account_owner_id,
        base_organization.deel_it_solutions_consultant_id,
        base_organization.gs_company_id,
        base_organization.hris_solutions_consultant_id,

        -- Strings
        base_organization.name,
        base_organization.legal_company_name,
        base_organization.legal_company_name_clean,
        base_organization.domain,
        base_organization.type,
        base_organization.compliance_review,
        base_organization.organization_admin_emails,
        base_organization.organization_admin_user_ids,
        base_organization.team_manager_emails,
        base_organization.account_name,
        base_organization.account_type,
        base_organization.website,
        base_organization.headquarters_country,
        base_organization.billing_country_code,
        base_organization.legal_entity_country_code,
        base_organization.legal_entity_province,
        base_organization.legal_entity_city,
        base_organization.source,
        base_organization.company_segment,
        base_organization.company_size_segment,
        base_organization.account_csm_segment, -- this is a segmenting specific to cs team
        base_organization.expected_csm_client_segment,
        base_organization.industry,
        base_organization.account_owner,
        base_organization.account_owner_email,
        base_organization.account_owner_region,
        base_organization.account_owner_sub_region,
        base_organization.account_owner_segment,
        base_organization.account_owner_manager_name,
        base_organization.account_owner_management_email_chain,
        base_organization.sf_onboarding_manager_name,
        base_organization.csm,
        base_organization.csm_email,
        base_organization.csm_management_email_chain,
        base_organization.sdr_owner,
        base_organization.sdr_owner_email,
        base_organization.alliance_account_name,
        base_organization.alliance_manager,
        base_organization.financial_poc_full_name,
        base_organization.financial_poc_email,
        base_organization.poc_first_name,
        base_organization.poc_last_name,
        base_organization.poc_email,
        base_organization.poc_phone_number,
        base_organization.poc_profile_id,
        base_organization.poc_emails_list,
        base_organization.poc_full_names_list,
        base_organization.credit_control_email,
        base_organization.cs_customer_tier,
        base_organization.main_poc_territory,
        base_organization.ae_territory_designation,
        base_organization.sf_onboarding_status,
        base_organization.sf_stage,
        base_organization.csm_journey,
        base_organization.collections_handover_reason,
        base_organization.netx_description,
        base_organization.netx_type,
        base_organization.netx_status,
        base_organization.partner_ref_code,
        base_organization.eor_early_invoice_currency,
        base_organization.engage_apps_active_list,
        base_organization.screening_status,
        gp_entities.active_gp_country_codes_list,
        base_organization.slack_channel_name,
        base_organization.peo_hrx_manager_full_name,
        base_organization.peo_hrx_manager_email,
        base_organization.line_item_approval_policy_type,
        base_organization.deel_it_sdr_owner,
        base_organization.deel_it_sdr_email,
        base_organization.deel_it_solution_consultant,
        base_organization.deel_it_solution_consultant_email,
        base_organization.mobility_sdr_account_owner,
        base_organization.mobility_sdr_account_owner_email,
        base_organization.linkedin_url,
        base_organization.enabled_integrations,
        base_organization.account_access_email_chain,
        base_organization.deel_it_csm_owner,
        base_organization.deel_it_csm_email,
        churn_reason.churned_reason,
        churn_reason.churned_sub_reason,
        base_organization.account_tags,
        base_organization.hris_solutions_consultant_name,
        base_organization.hris_solutions_consultant_email,
        base_organization.tag_name_list,

        -- Numbers
        base_organization.count_entities,
        base_organization.count_cdd_entities,
        base_organization.count_cdd_approved_entities,
        datediff('months', base_organization.first_payment_date_including_deposits, current_date()) as org_age_in_months,
        base_organization.average_ticket_sentiment,
        base_organization.churn_predicted_probability,
        base_organization.num_custom_documents,
        base_organization.total_workforce,
        base_organization.total_workforce_nam,
        base_organization.total_workforce_latam,
        base_organization.total_workforce_emea,
        base_organization.total_workforce_apac,
        base_organization.payment_settings_late_payment_fee,
        ios.milestone_reminder_due_days,
        ios.payg_reminder_due_days,
        base_organization.netx_fee,
        base_organization.slack_node,
        base_organization.median_hours_to_onboard_deel_talent,
        base_organization.days_since_earliest_overdue_plugins_invoice_due_date,

        -- Invoices
        base_organization.count_eor_overdue_invoices,
        base_organization.total_eor_overdue_invoices_amount,

        -- Equity Counts
        base_organization.count_equities,
        base_organization.count_profiles_w_equity,
        equity_workers.count_profiles_eligible_for_equity,

        -- Active Contracts Stats
        active_contract_stats.count_total_contracts_active,
        active_contract_stats.count_eor_contracts_active,
        active_contract_stats.count_milestone_contracts_active,
        active_contract_stats.count_fixed_contracts_active,
        active_contract_stats.count_payg_contracts_active,
        active_contract_stats.count_shielded_contracts_active,
        active_contract_stats.count_gp_contracts_active,
        active_contract_stats.count_hris_contracts_active,
        active_contract_stats.count_peo_contracts_active,
        active_contract_stats.count_total_contracts_active_w_work_visa,
        active_contract_stats.count_total_contracts_active_w_premium,
        active_contract_stats.count_eor_contracts_active_with_mobility,
        active_contract_stats.count_hourly_eor_contracts_active,
        active_contract_stats.count_usp_contracts_active,
        active_contract_stats.count_hris_not_lw_contracts_active,

        -- Contract Stats
        contracts_input.eor_contracts_count,
        contracts_input.noneor_contracts_count,
        contracts_input.total_contracts_ever,
        contracts_input.total_eor_contracts_ever,
        contracts_input.total_contracts_ever_w_work_visa,
        contracts_input.total_contracts_ever_w_bgc,
        ccebo.count_countries_five_eor,
        ccebo.count_countries_three_eor,
        base_organization.netx_days_until_payment_due,

        -- MRR
        base_organization.account_initial_mrr,
        organization_revenues_monthly_previous.mrr_in_usd as sum_mrr,
        organization_revenues_monthly_previous.eor_mrr_in_usd as sum_eor_mrr,
        organization_revenues_monthly_previous.milestone_mrr_in_usd as sum_milestone_mrr,
        organization_revenues_monthly_previous.fixed_mrr_in_usd as sum_fixed_mrr,
        organization_revenues_monthly_previous.payg_mrr_in_usd as sum_payg_mrr,
        organization_revenues_monthly_previous.shield_mrr_in_usd as sum_shield_mrr,
        organization_revenues_monthly_previous.other_mrr_in_usd as sum_other_mrr,
        -- Revenue
        organization_revenues_monthly_previous.latest_saas_revenue_change as latest_revenue_saas_change,
        organization_revenues_monthly_previous.saas_revenue_in_usd
        - organization_revenues_monthly_previous.previous_saas_revenue_in_usd as latest_revenue_saas_diff,
        organization_revenues_monthly_previous.latest_revenue_change,
        organization_revenues_monthly_previous.revenue_in_usd as last_month_revenue,
        organization_revenues_monthly_previous.saas_revenue_in_usd as last_month_revenue_saas,
        organization_revenues_monthly_previous.gp_revenue_in_usd as last_month_revenue_gp,
        organization_revenues_monthly_previous.peo_revenue_in_usd as last_month_revenue_peo,
        organization_revenues_monthly_previous.non_saas_revenue_in_usd as last_month_revenue_non_saas,
        organization_saas_revenue_latest_6months.saas_revenue_latest_6months,
        organization_revenues_monthly_current.total_revenue_in_usd as total_revenue,
        organization_revenues_monthly_current.total_saas_revenue_in_usd as total_revenue_saas,
        organization_revenues_monthly_current.total_eor_revenue_in_usd as total_revenue_eor,
        organization_revenues_monthly_current.total_contractor_revenue_in_usd as total_revenue_contractor,
        organization_revenues_monthly_current.total_shield_revenue_in_usd as total_revenue_shield,
        organization_revenues_monthly_current.total_gp_revenue_in_usd as total_revenue_gp,
        organization_revenues_monthly_current.total_peo_revenue_in_usd as total_revenue_peo,
        organization_revenues_monthly_current.total_other_revenue_in_usd as total_revenue_other,
        -- ARR
        organization_revenues_monthly_previous.arr_in_usd as total_arr,
        organization_revenues_monthly_previous.saas_arr_in_usd as total_arr_saas,
        organization_revenues_monthly_previous.non_saas_arr_in_usd as total_arr_non_saas,
        -- Credit Control
        base_organization.credit_score_probability,
        base_organization.credit_score,
        base_organization.credit_control_tags_list,
        base_organization.simplified_credit_control_tag,

        -- Boolean
        coalesce(org_payable_metric.was_organization_payable_last_month, false) as was_organization_payable_last_month,
        base_organization.deel_hr_enabled,
        base_organization.has_early_invoice_processing,
        base_organization.is_ea_redlining_allowed,
        base_organization.is_ea_review_allowed,
        base_organization.ea_review_default_value,
        base_organization.is_eor_amendments_v2_enabled,
        base_organization.engage_billing_status,
        base_organization.is_offboarding_fee_waived,
        base_organization.is_auto_billing_enabled,
        base_organization.is_autopay_enabled,
        connected_integrations.has_integration,
        connected_integrations.has_active_integration,
        connected_integrations.has_active_hris_integration,
        connected_integrations.ever_had_active_integration,
        connected_integrations.ever_had_integration,
        connected_integrations.ever_had_active_hris_integration,
        iff(fake_org_definition.organization_id is not null, true, false) as is_fake_org,
        base_organization.is_churn,
        iff(contracts_input.eor_contracts_healthcare_offered_count > 0, true, false) as was_eor_healthcare_ever_offered,
        base_organization.is_tfour_release,
        base_organization.is_using_api,
        org_ent_nam.organization_id is not null as has_entity_in_nam,
        base_organization.is_trading_company,
        base_organization.is_hris_gender_field_enabled,
        base_organization.is_hris_ethnicity_field_enabled,
        base_organization.is_hris_neurodiversity_field_enabled,
        base_organization.is_hris_pronouns_field_enabled,
        base_organization.is_hris_sexual_orientation_field_enabled,
        base_organization.is_hris_religious_beliefs_field_enabled,
        base_organization.is_hris_veteran_status_field_enabled,
        base_organization.is_hris_disability_status_field_enabled,
        base_organization.is_hris_direct_employee_payroll_data_collection_enabled,
        base_organization.is_daily_digest_active,
        base_organization.is_support_enabled,
        oo.is_onboarding_completed,
        base_organization.is_opted_out_of_reference_participation,
        base_organization.has_mandatory_overdue_fee,
        base_organization.is_verification_letter_settings_enabled,
        order_forms.has_active_order_form,
        order_forms.has_active_or_signed_order_form,
        base_organization.key_client_tier_exception,

        -- Booleans - Product Activation
        base_organization.has_api_enabled,
        base_organization.has_insights_enabled,
        base_organization.is_global_payroll_enabled,
        base_organization.is_deel_plugins_enabled,
        base_organization.is_deel_peo_enabled,
        base_organization.is_deel_shield_enabled,
        base_organization.is_deel_engage_performance_enabled,
        base_organization.is_deel_engage_learning_enabled,
        base_organization.is_deel_engage_career_enabled,
        base_organization.is_deel_engage_enabled,
        base_organization.is_deel_engage_surveys_enabled,
        base_organization.is_usp_enabled,
        base_organization.is_deel_it_enabled,
        base_organization.has_equity,
        eeo.is_enabled as is_org_equity_enabled, -- enabling is only necessary for eor employees
        coalesce(eeo.is_enabled_as_deel_grant, null) as is_org_enabled_as_deel_grant,
        coalesce(eeo.is_enabled_as_direct_grant, null) as is_org_enabled_as_direct_grant,
        base_organization.is_eor_early_invoice_enabled,
        base_organization.is_whitelabel_enabled,
        ios.has_enabled_milestone_due_date_reminder,
        ios.has_enabled_payg_due_date_reminder,
        coalesce(eos.is_eor_ea_library_enabled, false) as is_eor_ea_library_enabled,
        coalesce(eos.is_eor_amendment_approval_invitation_enabled, false) as is_eor_amendment_approval_invitation_enabled,
        base_organization.has_contract_creation_approval_policy,
        base_organization.deel_it_status,
        base_organization.multiple_signatures,
        base_organization.contract_creation_approval_policy_status,
        base_organization.has_ats_enabled,
        base_organization.has_reseller_tag,
        base_organization.has_paygroup_tag,
        base_organization.is_workforce_planning_enabled,
        base_organization.is_active_deel_talent_partner,

        -- Booleans - Product Interest
        base_organization.has_product_interest,
        base_organization.has_eor_interest,
        base_organization.has_ic_interest,
        base_organization.has_deel_hr_interest,
        base_organization.has_gp_interest,
        base_organization.has_engage_interest,
        base_organization.has_peo_interest,

        -- Booleans - Payroll and Payment Milestones from payroll cycle tracker
        ppm.count_gp_entities_milestone_due_today,
        ppm.count_gp_entities_milestone_overdue,
        ppm.count_gp_entities_submission_milestone_overdue,
        ppm.count_gp_entities_approval_milestone_overdue,
        ppm.count_gp_entities_payment_receipt_milestone_overdue,


        -- TODO: delete lines after new NavBar release EoQ2 2024
        ----
        iff(top_nav_orgs.organization_id is null, false, true) as was_seed_organization_used_in_survey,
        iff(amplitude_orgs.organization_id is null, false, true) as was_amplitude_organization_used_in_survey,
        ----

        -- Booleans - Credit Control
        base_organization.is_contractor_payout_blocked,
        base_organization.is_deposit_refund_blocked,
        base_organization.is_blocked,
        base_organization.credit_score_prediction,
        base_organization.has_entities_w_gp_early_payouts_allowed,
        base_organization.has_entities_w_gp_notifications_enabled,
        base_organization.has_entities_w_eor_early_payouts_allowed,
        base_organization.has_entities_w_eor_notifications_enabled,
        base_organization.has_blocked_withdrawals_from_balance,
        base_organization.is_written_off,
        base_organization.is_earned_wage_access_enabled,
        base_organization.is_eor_contract_onboarding_blocked,
        base_organization.is_increasing_eor_spending_blocked,
        base_organization.is_gp_deposit_refunds_blocked,
        base_organization.has_paid_all_first_invoices_ontime,

        -- Dates
        base_organization.first_payment_date_including_deposits,
        base_organization.last_payment_date_including_deposits,
        base_organization.first_deposit_date,
        base_organization.first_payment_date,
        base_organization.last_payment_date,
        base_organization.first_prepaid_invoice_payment_date,
        base_organization.last_prepaid_invoice_payment_date,
        base_organization.crediting_window_start,
        base_organization.crediting_window_end,
        base_organization.crediting_window_end_original,
        contracts_input.first_revenue_date,
        org_ic_discount_end_dates.max_discount_ic_end_at,
        connected_integrations.min_integration_date,
        base_organization.last_saas_revenue_date,
        base_organization.max_churn_month,
        base_organization.mandatory_overdue_fee_setting_created_at,
        order_forms.first_order_form_signed_date,
        order_forms.last_order_form_signed_date,
        order_forms.first_order_form_start_date,
        order_forms.last_order_form_end_date,


        -- Timestamps
        oo.onboarding_completed_at,
        base_organization.deel_hr_access_status_changed_at,
        base_organization.first_due_date,
        base_organization.first_real_invoice_created_at,
        base_organization.max_eor_overdue_invoice_due_at,
        base_organization.min_eor_overdue_invoice_due_at,
        base_organization.ea_redlining_enabled_date,
        base_organization.msa_client_first_signature_timestamp,
        base_organization.pts_target_first_payment_date,
        base_organization.churn_predicted_at,
        base_organization.eor_early_invoice_enabled_at,
        base_organization.created_at as created_date,
        base_organization.netx_terms_created_at,
        base_organization.first_credit_score_created_at,
        base_organization.ats_enabled_at,
        base_organization.first_contract_activated_at,
        base_organization.first_contract_created_at,

        -- Timestamps - Product Activation
        base_organization.global_payroll_last_enabled_at,
        base_organization.deel_plugins_last_enabled_at,
        base_organization.deel_peo_last_enabled_at,
        base_organization.deel_shield_last_enabled_at,
        base_organization.deel_engage_performance_last_enabled_at,
        base_organization.deel_engage_career_last_enabled_at,
        base_organization.deel_engage_learning_last_enabled_at,
        base_organization.deel_engage_last_enabled_at,
        base_organization.deel_engage_surveys_last_enabled_at,
        base_organization.usp_enabled_at,
        base_organization.first_equity_at,
        eeo.created_at as org_equity_enabled_at, -- enabling is only necessary for eor employees
        base_organization.insights_enabled_at, --null if insights were enabled before 2024 Feb 28
        base_organization.default_insights_enabled_at,
        base_organization.whitelabel_enabled_at,
        base_organization.deel_it_activated_at,
        base_organization.is_skip_severance_deposit_enabled,
        base_organization.is_skip_sensitive_severance_deposit_enabled,
        base_organization.first_eor_invoice_due_date,
        base_organization.workforce_planning_last_enabled_at,
        base_organization.auto_billing_first_enabled_at,
        base_organization.auto_billing_last_enabled_at,
        base_organization.autopay_first_enabled_at,
        base_organization.autopay_last_enabled_at,
        base_organization.ewa_activated_at,

        -- Timestamps - Integrations
        connected_integrations.min_not_deleted_integration_installed_at,
        connected_integrations.min_not_deleted_integration_activated_at,
        connected_integrations.max_integration_deleted_at,
        connected_integrations.max_deleted_integration_activated_at

        -- Semi Structured Data

    from {{ ref('base_organization') }} as base_organization
        left join fake_org_definition
            on base_organization.organization_id = fake_org_definition.organization_id
        left join organization_saas_revenue_latest_6months
            on base_organization.organization_id = organization_saas_revenue_latest_6months.organization_id
        left join contracts_input
            on base_organization.organization_id = contracts_input.organization_id
        left join active_contract_stats
            on base_organization.organization_id = active_contract_stats.organization_id
        left join organization_revenues_monthly_previous
            on base_organization.organization_id = organization_revenues_monthly_previous.organization_id
        left join organization_revenues_monthly_current
            on base_organization.organization_id = organization_revenues_monthly_current.organization_id
        left join connected_integrations
            on base_organization.organization_id = connected_integrations.organization_id
        left join org_ic_discount_end_dates
            on base_organization.organization_id = org_ic_discount_end_dates.organization_id
        left join {{ ref('int_organization_salesforce') }} as salesforce_accounts
            on base_organization.organization_id = salesforce_accounts.organization_id
        left join org_ent_nam
            on base_organization.organization_id = org_ent_nam.organization_id
        left join count_country_eor_by_org as ccebo
            on base_organization.organization_id = ccebo.organization_id
        left join {{ ref('stg_deel_public__equity_enabled_organizations') }} as eeo
            on base_organization.organization_id = eeo.organization_id
        left join equity_eligible_workers as equity_workers
            on base_organization.organization_id = equity_workers.organization_id
        left join organization_onboarding as oo
            on base_organization.organization_id = oo.organization_id
        left join payroll_payment_milestones as ppm
            on base_organization.organization_id = ppm.organization_id
        left join ic_org_settings as ios
            on base_organization.organization_id = ios.organization_id
        left join eor_org_settings as eos
            on base_organization.organization_id = eos.organization_id

        -- TODO: delete lines after new NavBar release EoQ2 2024
        ----
        left join top_nav_orgs
            on base_organization.organization_id = top_nav_orgs.organization_id
        left join amplitude_orgs
            on base_organization.organization_id = amplitude_orgs.organization_id
        left join gp_entities
            on base_organization.organization_id = gp_entities.organization_id
        left join organization_payable_metric as org_payable_metric
            on base_organization.organization_id = org_payable_metric.organization_id
        left join order_forms
            on base_organization.organization_id = order_forms.organization_id
        left join churn_reason
            on base_organization.organization_id = churn_reason.organization_id
)

select *
from final
