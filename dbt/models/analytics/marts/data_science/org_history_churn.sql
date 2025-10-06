-- org_history_churn.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_monthly']
) }}

with org_monthly_analysis as (
    select
        unique_key,
        organization_id,
        reporting_month as analysed_month,
        is_under_500_usd,
        is_churning_end_of_month,
        is_churned_end_of_month,
        is_at_risk,
        has_high_risk_competitor,
        is_protected_client,
        is_golden_organization,
        had_escalations_previous_month,
        had_escalations_3m_ago,
        has_order_form,
        is_high_growth_client_3m_based_on_initial_segment,
        is_high_growth_client_3m_based_on_final_segment,
        is_high_growth_client_6m_based_on_initial_segment,
        is_high_growth_client_6m_based_on_final_segment,
        is_high_growth_client_12m_based_on_initial_segment,
        is_high_growth_client_12m_based_on_final_segment,
        is_deel_advocate,
        is_payspace_organization,
        was_payspace_organization_2m,
        was_payspace_organization_12m,
        saas_revenue_activity_type,
        client_engagement_status,
        client_engagement_status_2m,
        csm_engagement_framework_status,
        csm_engagement_framework_status_2m,
        engagement_strength,
        engagement_strength_2m,
        saas_generating_primary_product_codes,
        revenue_usd,
        revenue_usd_1m,
        saas_revenue_usd,
        saas_revenue_usd_1m,
        mrr_expanded_yoy,
        mrr_cross_sell_yoy,
        mrr_mom,
        mrr_contracted_yoy,
        mrr_new_mom,
        mrr_expanded_mom,
        mrr_contracted_mom,
        engagement_window_length,
        csm_engagement_framework_score,
        csm_engagement_framework_score_2m,
        days_since_last_activity,
        days_since_last_non_email_activity,
        data_score,
        data_score_2m,
        risk_score,
        risk_score_2m,
        consolidation_score,
        consolidation_score_2m,
        tech_stack_score,
        tech_stack_score_2m,
        total_golden_points,
        golden_threshold,
        num_saas_generating_primary_products,
        workers_active_start_of_month,
        coalesce(
            lead(is_churning_end_of_month, 2)
                over (partition by organization_id order by reporting_month),
            false
        ) as churned_long
    from {{ ref('fact_success_organization_monthly') }}
    where is_active_start_of_month = true
),

contracts as (
    -- Filter and lighter preprocess contracts as frequently used
    select
        c.contract_oid,
        c.organization_id,
        c.is_shielded,
        c.payment_cycle_scale,
        c.contract_type_main,
        c.contract_type_group,
        c.created_at,
        c.activated_at::date as activation_date,
        c.deactivated_at::date as deactivation_date
    from {{ ref('int_contracts') }} as c
    where c.contract_id > 0
),

invoices as (
    -- Filter and preprocess invoices as frequently used
    select
        organization_id,
        paid_at,
        coalesce(
            amount_usd,
            amount / coalesce(currency_rates['rates'][currency], 1)::numeric(38, 8)
        ) as amount_usd,
        iff(contract_id > 0, 'real', 'deel') as invoice_type
    from {{ ref('int_child_invoices') }}
    where
        is_paid = true
        and type = 'PAYMENT'
),

legal_entities as (
    select
        le.organization_id,
        oma.analysed_month,
        le.country_code,
        count(*) as total_entities,
        sum(case when le.legal_type = 'company' then 1 else 0 end) as total_company_entities,
        sum(case when le.registration_number is not null then 1 else 0 end) as total_entities_with_registration
    from
        org_monthly_analysis as oma
        left join {{ ref('int_legal_entity') }} as le
            on oma.organization_id = le.organization_id
    where le.created_at < oma.analysed_month
    group by le.organization_id, oma.analysed_month, le.country_code
    qualify row_number() over (
        partition by
            le.organization_id
        order by
            count(le.country_code) desc,
            sum(case when le.legal_type = 'company' then 1 else 0 end) desc,
            sum(case when le.registration_number is not null then 1 else 0 end) desc,
            le.organization_id desc
    ) = 1
),


invoice_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(*) as total_invoices,
        min(i.paid_at) as first_invoice_paid_at,
        max(i.paid_at) as last_invoice_paid_at,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '1 month'
                then 1
            else 0
        end) as invoices_paid_lag_1,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '2 months'
                and i.paid_at < oma.analysed_month - interval '1 month'
                then 1
            else 0
        end) as invoices_paid_lag_2,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '3 months'
                and i.paid_at < oma.analysed_month - interval '2 months'
                then 1
            else 0
        end) as invoices_paid_lag_3,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '3 months'
                then 1
            else 0
        end) as invoices_paid_3_months,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '6 months'
                then 1
            else 0
        end) as invoices_paid_6_months,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '12 months'
                then 1
            else 0
        end) as invoices_paid_12_months,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '1 month'
                and i.invoice_type = 'real'
                then i.amount_usd
            else 0
        end) as real_invoices_amount_lag_1,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '2 months'
                and i.paid_at < oma.analysed_month - interval '1 month'
                and i.invoice_type = 'real'
                then i.amount_usd
            else 0
        end) as real_invoices_amount_lag_2,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '3 months'
                and i.paid_at < oma.analysed_month - interval '2 months'
                and i.invoice_type = 'real'
                then i.amount_usd
            else 0
        end) as real_invoices_amount_lag_3,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '3 months'
                and i.invoice_type = 'real'
                then i.amount_usd
            else 0
        end) as real_invoices_amount_3_months,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '6 months'
                and i.invoice_type = 'real'
                then i.amount_usd
            else 0
        end) as real_invoices_amount_6_months,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '12 months'
                and i.invoice_type = 'real'
                then i.amount_usd
            else 0
        end) as real_invoices_amount_12_months,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '3 months'
                and i.invoice_type = 'deel'
                then i.amount_usd
            else 0
        end) as deel_invoices_amount_3_months,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '6 months'
                and i.invoice_type = 'deel'
                then i.amount_usd
            else 0
        end) as deel_invoices_amount_6_months,
        sum(case
            when
                i.paid_at >= oma.analysed_month - interval '12 months'
                and i.invoice_type = 'deel'
                then i.amount_usd
            else 0
        end) as deel_invoices_amount_12_months
    from
        org_monthly_analysis as oma
        left join invoices as i
            on oma.organization_id = i.organization_id
    where i.paid_at < oma.analysed_month
    group by oma.organization_id, oma.analysed_month
),

revenue_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        sum(case
            when
                rs.is_saas = true
                and fr.sales_revenue_date >= oma.analysed_month - interval '1 month'
                then fr.revenue_in_usd
            else 0
        end) as total_saas_rev_usd_lag_1,
        sum(case
            when
                rs.is_saas = true
                and fr.sales_revenue_date >= oma.analysed_month - interval '2 months'
                and fr.sales_revenue_date < oma.analysed_month - interval '1 month'
                then fr.revenue_in_usd
            else 0
        end) as total_saas_rev_usd_lag_2,
        sum(case
            when
                rs.is_saas = true
                and fr.sales_revenue_date >= oma.analysed_month - interval '3 months'
                and fr.sales_revenue_date < oma.analysed_month - interval '2 months'
                then fr.revenue_in_usd
            else 0
        end) as total_saas_rev_usd_lag_3,
        sum(case
            when
                rs.is_saas = true
                and fr.sales_revenue_date >= oma.analysed_month - interval '3 months'
                then fr.revenue_in_usd
            else 0
        end) as total_saas_rev_usd_3_months,
        sum(case
            when
                rs.is_saas = true
                and fr.sales_revenue_date >= oma.analysed_month - interval '6 months'
                then fr.revenue_in_usd
            else 0
        end) as total_saas_rev_usd_6_months,
        sum(case
            when
                rs.is_saas = true
                and fr.sales_revenue_date >= oma.analysed_month - interval '12 months'
                then fr.revenue_in_usd
            else 0
        end) as total_saas_rev_usd_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('fact_revenues_base') }} as fr
            on oma.organization_id = fr.organization_id
        inner join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
    where fr.sales_revenue_date < oma.analysed_month
    group by oma.organization_id, oma.analysed_month
),

contracts_activity as (
    select
        contract_oid,
        organization_id,
        date_trunc('month', date) as analysed_month,
        boolor_agg(ic_is_contract_payable_current_month) as is_payable
    from {{ ref('int_contract_activity_daily') }}
    where
        is_active_on_date = true
        and contract_id > 0
    group by contract_oid, organization_id, date_trunc('month', date)
),

contracts_payable as (
    select
        contract_oid,
        organization_id,
        analysed_month,
        coalesce(is_payable, false) as is_payable,
        coalesce(
            lag(is_payable, 1) over (partition by contract_oid order by analysed_month),
            false
        ) as is_payable_last_month
    from contracts_activity
),

organization_month_contracts_payable as (
    select
        organization_id,
        analysed_month,
        sum(iff(is_payable, 1, 0)) as active_payable_contracts,
        sum(iff(is_payable, 0, 1)) as active_non_payable_contracts,
        sum(iff(is_payable_last_month, 1, 0)) as active_payable_last_month_contracts,
        sum(iff(is_payable_last_month, 0, 1)) as active_non_payable_last_month_contracts
    from contracts_payable
    group by organization_id, analysed_month
),

active_contracts_metrics_without_payable_infos as (
    select
        organization_id,
        reporting_month as analysed_month,
        sum(contracts_active_monthly) as total_contracts,
        round(sum(avg_days_to_deactivation * contracts_active_monthly) / nullifzero(sum(contracts_active_monthly)), 2)
            as avg_contract_days_to_deactivation,
        max(max_days_to_deactivation) as max_contract_days_to_deactivation,
        max(months_since_first_active_contract_activated) as months_since_first_active_contract_activated,
        min(months_since_last_active_contract_activated) as months_since_last_active_contract_activated,
        sum(active_ic_contracts) as active_ic_contracts,
        sum(active_eor_contracts) as active_eor_contracts,
        sum(active_gp_contracts) as active_gp_contracts,
        sum(active_peo_contracts) as active_peo_contracts,
        sum(active_shield_contracts) as active_shield_contracts,
        sum(contracts_active_daily_payment_frequency) as contracts_daily_frequency,
        sum(contracts_active_weekly_payment_frequency) as contracts_weekly_frequency,
        sum(contracts_active_semimonthly_payment_frequency) as contracts_semimonthly_frequency,
        sum(contracts_active_monthly_payment_frequency) as contracts_monthly_frequency,
        sum(contracts_active_other_payment_frequency) as contracts_other_frequency
    from
        {{ ref('int_organization_contracts_monthly') }}
    where organization_id != 'no_organization_attributed'
    group by organization_id, reporting_month
),

org_active_hris_contracts as (
    select
        organization_id,
        date_trunc('month', date) as analysed_month,
        count(distinct iff(contract_type_main = 'hris', contract_oid, null)) as active_hris_contracts
    from {{ ref('int_contract_activity_daily') }}
    group by organization_id, date_trunc('month', date)

),

active_contracts_metrics as (
    select
        acm.*,
        cp.active_payable_contracts,
        cp.active_non_payable_contracts,
        cp.active_payable_last_month_contracts,
        cp.active_non_payable_last_month_contracts,
        ahrisc.active_hris_contracts
    from active_contracts_metrics_without_payable_infos as acm
        left join organization_month_contracts_payable as cp
            on acm.organization_id = cp.organization_id and acm.analysed_month = cp.analysed_month
        left join org_active_hris_contracts as ahrisc
            on acm.organization_id = ahrisc.organization_id and acm.analysed_month = ahrisc.analysed_month

),

contract_created_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        max(c.created_at) as last_contract_created_at,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as contracts_created_1_month,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '2 months')
                and c.created_at < (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as contracts_created_lag_2,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '3 months')
                and c.created_at < (oma.analysed_month - interval '2 months')
                then 1
            else 0
        end) as contracts_created_lag_3,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '3 months')
                then 1
            else 0
        end) as contracts_created_3_months,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '6 months')
                then 1
            else 0
        end) as contracts_created_6_months,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '12 months')
                then 1
            else 0
        end) as contracts_created_12_months,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '1 month')
                and c.contract_type_group = 'eor'
                then 1
            else 0
        end) as eor_contracts_created_1_month,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '3 months')
                and c.contract_type_group = 'eor'
                then 1
            else 0
        end) as eor_contracts_created_3_months,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '6 months')
                and c.contract_type_group = 'eor'
                then 1
            else 0
        end) as eor_contracts_created_6_months,
        sum(case
            when
                c.created_at >= (oma.analysed_month - interval '12 months')
                and c.contract_type_group = 'eor'
                then 1
            else 0
        end) as eor_contracts_created_12_months
    from
        org_monthly_analysis as oma
        left join contracts as c
            on oma.organization_id = c.organization_id
    where c.created_at < oma.analysed_month
    group by oma.organization_id, oma.analysed_month
),

csat_reviews as (
    select
        profile_id,
        created_at,
        case
            when rating = 'bad' then -1
            when rating = 'neutral' then 0
            when rating = 'good' then 1
            else 0
        end as csat_score
    from {{ ref('stg_deel_public__product_reviews') }}
),

csat_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        sum(case
            when
                cr.created_at >= (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as csat_reviews_lag_1,
        sum(case
            when
                cr.created_at >= (oma.analysed_month - interval '2 months')
                and cr.created_at < (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as csat_reviews_lag_2,
        sum(case
            when
                cr.created_at >= (oma.analysed_month - interval '3 months')
                and cr.created_at < (oma.analysed_month - interval '2 months')
                then 1
            else 0
        end) as csat_reviews_lag_3,
        avg(case
            when cr.created_at >= (oma.analysed_month - interval '1 month')
                then cr.csat_score
        end) as csat_reviews_score_lag_1,
        avg(case
            when
                cr.created_at >= (oma.analysed_month - interval '2 months')
                and cr.created_at < (oma.analysed_month - interval '1 month')
                then cr.csat_score
        end) as csat_reviews_score_lag_2,
        avg(case
            when
                cr.created_at >= (oma.analysed_month - interval '3 months')
                and cr.created_at < (oma.analysed_month - interval '2 months')
                then cr.csat_score
        end) as csat_reviews_score_lag_3
    from
        org_monthly_analysis as oma
        left join {{ ref('base_team') }} as te
            on oma.organization_id = te.organization_id
        left join {{ ref('int_team_profiles') }} as tp
            on te.team_id = tp.team_id
        left join csat_reviews as cr
            on tp.profile_id = cr.profile_id
    where cr.created_at < oma.analysed_month
    group by oma.organization_id, oma.analysed_month
),

team_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        listagg(te.team_countries_array, ',') as team_countries_array,
        max(te.created_at) as last_team_created_at,
        count(*) as total_teams,
        sum(iff(te.is_auto_pay_enabled, 1, 0)) as total_teams_with_autopay,
        sum(case
            when
                te.created_at >= (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as teams_created_lag_1,
        sum(case
            when
                te.created_at >= (oma.analysed_month - interval '2 months')
                and te.created_at < (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as teams_created_lag_2,
        sum(case
            when
                te.created_at >= (oma.analysed_month - interval '3 months')
                and te.created_at < (oma.analysed_month - interval '2 months')
                then 1
            else 0
        end) as teams_created_lag_3,
        sum(case
            when
                te.created_at >= (oma.analysed_month - interval '3 months')
                then 1
            else 0
        end) as teams_created_3_months,
        sum(case
            when
                te.created_at >= (oma.analysed_month - interval '6 months')
                then 1
            else 0
        end) as teams_created_6_months,
        sum(case
            when
                te.created_at >= (oma.analysed_month - interval '12 months')
                then 1
            else 0
        end) as teams_created_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('base_team') }} as te
            on oma.organization_id = te.organization_id
    where te.created_at < oma.analysed_month
    group by oma.organization_id, oma.analysed_month
),

profile_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        max(p.created_at) as last_profile_created_at,
        count(*) as total_profiles,
        sum(iff(p.kyc in ('trusted', 'verified'), 1, 0)) as total_kyc_profiles,
        sum(iff(u.is_blocked = 'true', 1, 0)) as total_blocked_profiles,
        sum(case
            when
                p.created_at >= (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as profiles_created_lag_1,
        sum(case
            when
                p.created_at >= (oma.analysed_month - interval '2 months')
                and p.created_at < (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as profiles_created_lag_2,
        sum(case
            when
                p.created_at >= (oma.analysed_month - interval '3 months')
                and p.created_at < (oma.analysed_month - interval '2 months')
                then 1
            else 0
        end) as profiles_created_lag_3,
        sum(case
            when
                p.created_at >= (oma.analysed_month - interval '3 months')
                then 1
            else 0
        end) as profiles_created_3_months,
        sum(case
            when
                p.created_at >= (oma.analysed_month - interval '6 months')
                then 1
            else 0
        end) as profiles_created_6_months,
        sum(case
            when
                p.created_at >= (oma.analysed_month - interval '12 months')
                then 1
            else 0
        end) as profiles_created_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('base_team') }} as te
            on oma.organization_id = te.organization_id
        left join {{ ref('int_team_profiles') }} as tp
            on te.team_id = tp.team_id
        left join {{ ref('int_profile') }} as p
            on tp.profile_id = p.profile_id
        left join {{ ref('stg_deel_public__users') }} as u
            on p.user_id = u.user_id
    where p.created_at < oma.analysed_month
    group by oma.organization_id, oma.analysed_month
),

workflow_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(distinct w.hris_workflow_id) as total_active_workflows
    from
        org_monthly_analysis as oma
        left join {{ ref('stg_deel_public__hris_workflows') }} as w
            on oma.organization_id = w.organization_id
    where w.created_at < oma.analysed_month
    group by oma.organization_id, oma.analysed_month
),

active_integrations_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        sum(iff(i.integration_category = 'ats', 1, 0)) as count_active_ats_integrations,
        sum(iff(i.integration_category = 'accounting', 1, 0)) as count_active_bookkeeping_integrations,
        sum(iff(i.integration_category = 'calendar', 1, 0)) as count_active_calendar_integrations,
        sum(iff(i.integration_category = 'company communications', 1, 0)) as count_active_company_communications_integrations,
        sum(iff(i.integration_category = 'expense management', 1, 0)) as count_active_expense_management_integrations,
        sum(iff(i.integration_category = 'hris', 1, 0)) as count_active_hris_integrations,
        sum(iff(i.integration_category = 'sso', 1, 0)) as count_active_sso_integrations
    from
        org_monthly_analysis as oma
        left join {{ ref('int_integrations_base') }} as i
            on
                i.organization_id::int = oma.organization_id
                and oma.analysed_month between
                date(i.integration_activated_at) and coalesce(date(i.integration_deleted_at), current_date())
    where
        i.integration_created_at < oma.analysed_month
        and i.integration_built_by = 'deel'
    group by oma.organization_id, oma.analysed_month
),

accounting_integrations_synced as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(distinct syncs.integration_name) as total_synced_integrations,
        count(distinct syncs.integration_id) as total_synced_contractors
    from
        org_monthly_analysis as oma
        left join {{ ref('int_accounting_integration_syncs') }} as syncs
            on oma.organization_id = syncs.organization_id
    where
        syncs.sync_created_at < oma.analysed_month
        and syncs.sync_item in ('vendor', 'eor_vendor')
        and syncs.is_synced = true
    group by oma.organization_id, oma.analysed_month
),

hr_integrations_synced as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(distinct syncs.integration_name) as total_synced_integrations,
        count(distinct syncs.integration_id) as total_synced_contractors
    from
        org_monthly_analysis as oma
        left join {{ ref('int_integration_syncs') }} as syncs
            on oma.organization_id = syncs.organization_id
    where
        syncs.sync_created_at < oma.analysed_month
        and syncs.sync_item in ('employee', 'person')
        and syncs.is_synced = true
    group by oma.organization_id, oma.analysed_month
),

support_tickets as (
    select
        m.ticket_id,
        m.organization_id,
        m.created_at,
        m.ai_sentiment as sentiment,
        sr.agent_csat_score as csat_score,
        t.zd_rc_0 as last_chat_load_root_cause,
        count(case when sla.metric = 'requester_wait_time' then sla.ticket_id end) as count_requester_wait_time
    from
        {{ ref('zd_tickets_org_mapping') }} as m
        left join {{ ref('int_zendesk_support_deel__tickets') }} as t
            on m.ticket_id = t.ticket_id
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on t.group_id = g.group_id
        left join {{ ref('int_zendesk_support_deel__slas') }} as sla
            on t.ticket_id = sla.ticket_id
        left join {{ ref('int_zendesk_support_deel__tickets') }} as sr --to be replaced in the future for zowie staging file
            on m.ticket_id = sr.ticket_id
    where
        t.status != 'deleted'
        --- the following filters out anything that's not a user-created ticket
        and (t.via_channel != 'side_conversation' or t.via_channel is null)
        and (t.form_name != 'Support Internal requests' or t.form_name is null)
        and g.group_category = 'L1 Support'
        --- the following filters out noise (spam and duplicates)
        and t.zd_rc_0 is not null
        and t.zd_rc_0 not like '%other__internal_email'
        and t.zd_rc_0 not like '%other__random/spam__random/spam'
        and t.zd_rc_0 not like '%other__duplicate_conversation__duplicate_conversation'
    group by
        m.ticket_id,
        m.organization_id,
        m.created_at,
        m.ai_sentiment,
        sr.agent_csat_score,
        t.zd_rc_0
),

support_tickets_metrics as (
    select
        t.organization_id,
        oma.analysed_month,
        sum(case when t.created_at >= (oma.analysed_month - interval '1 month') then 1 else 0 end)
            as tickets_created_1_month,
        sum(case when t.created_at >= (oma.analysed_month - interval '3 months') then 1 else 0 end)
            as tickets_created_3_months,
        avg(case when t.created_at >= (oma.analysed_month - interval '1 month') then t.sentiment end)
            as avg_sentiment_1_month,
        avg(case when t.created_at >= (oma.analysed_month - interval '3 months') then t.sentiment end)
            as avg_sentiment_3_months,
        avg(case when t.created_at >= (oma.analysed_month - interval '1 month') then t.csat_score end)
            as avg_user_csat_score_1_month,
        avg(case when t.created_at >= (oma.analysed_month - interval '3 months') then t.csat_score end)
            as avg_user_csat_score_3_months,
        avg(case when t.created_at >= (oma.analysed_month - interval '1 month') then t.count_requester_wait_time end)
            as avg_wait_times_1_month,
        avg(case when t.created_at >= (oma.analysed_month - interval '3 months') then t.count_requester_wait_time end)
            as avg_wait_times_3_months
    from
        org_monthly_analysis as oma
        left join support_tickets as t
            on oma.organization_id = t.organization_id
    where t.created_at < oma.analysed_month
    group by t.organization_id, oma.analysed_month
),

support_tickets_onboarding_metrics as (
    select
        t.organization_id,
        oma.analysed_month,
        sum(case when t.created_at >= (oma.analysed_month - interval '1 month') then 1 else 0 end)
            as tickets_onboarding_created_1_month,
        sum(case when t.created_at >= (oma.analysed_month - interval '3 months') then 1 else 0 end)
            as tickets_onboarding_created_3_months,
        avg(case when t.created_at >= (oma.analysed_month - interval '1 month') then t.sentiment end)
            as avg_sentiment_onboarding_1_month,
        avg(case when t.created_at >= (oma.analysed_month - interval '3 months') then t.sentiment end)
            as avg_sentiment_onboarding_3_months,
        avg(case when t.created_at >= (oma.analysed_month - interval '1 month') then t.csat_score end)
            as avg_user_csat_score_onboarding_1_month,
        avg(case when t.created_at >= (oma.analysed_month - interval '3 months') then t.csat_score end)
            as avg_user_csat_score_onboarding_3_months
    from
        org_monthly_analysis as oma
        left join support_tickets as t
            on oma.organization_id = t.organization_id
    where
        t.created_at < oma.analysed_month
        and (
            t.last_chat_load_root_cause like 'account__contractor_setup%'
            or t.last_chat_load_root_cause like 'account__onboarding%'
            or t.last_chat_load_root_cause like 'eor__setup_stage%'
        )
    group by t.organization_id, oma.analysed_month
),

support_tickets_payroll_metrics as (
    select
        t.organization_id,
        oma.analysed_month,
        sum(case when t.created_at >= (oma.analysed_month - interval '1 month') then 1 else 0 end)
            as tickets_payroll_created_1_month,
        sum(case when t.created_at >= (oma.analysed_month - interval '3 months') then 1 else 0 end)
            as tickets_payroll_created_3_months,
        avg(case when t.created_at >= (oma.analysed_month - interval '1 month') then t.sentiment end)
            as avg_sentiment_payroll_1_month,
        avg(case when t.created_at >= (oma.analysed_month - interval '3 months') then t.sentiment end)
            as avg_sentiment_payroll_3_months,
        avg(case when t.created_at >= (oma.analysed_month - interval '1 month') then t.csat_score end)
            as avg_user_csat_score_payroll_1_month,
        avg(case when t.created_at >= (oma.analysed_month - interval '3 months') then t.csat_score end)
            as avg_user_csat_score_payroll_3_months
    from
        org_monthly_analysis as oma
        left join support_tickets as t
            on oma.organization_id = t.organization_id
    where
        t.created_at < oma.analysed_month
        and (
            t.last_chat_load_root_cause like 'eor__managing_existing_contract__payroll%'
            or t.last_chat_load_root_cause = 'payments__employee_payroll__missing_salary_payment'
            or t.last_chat_load_root_cause = 'eor__managing_existing_contract_payroll_cutoff_and_payout_date_confirmation_of_date'
            or t.last_chat_load_root_cause = 'global_payroll__client_question__payroll'
        )
    group by t.organization_id, oma.analysed_month
),

tickets_with_fastlane as (
    select
        st.ticket_id,
        m.organization_id,
        st.created_at
    from
        {{ ref('zd_tickets_org_mapping') }} as m
        left join {{ ref('int_zendesk_support_deel__tickets') }} as t
            on m.ticket_id = t.ticket_id
        left join support_tickets as st
            on t.internal_request_original_ticket_id = st.ticket_id
    where
        t.status != 'deleted'
        and t.is_fastlane_approved = true
        and st.ticket_id is not null
),

support_tickets_fastlane_metrics as (
    select
        t.organization_id,
        oma.analysed_month,
        sum(case when t.created_at >= (oma.analysed_month - interval '1 month') then 1 else 0 end)
            as tickets_fastlane_created_1_month,
        sum(case when t.created_at >= (oma.analysed_month - interval '3 months') then 1 else 0 end)
            as tickets_fastlane_created_3_months
    from
        org_monthly_analysis as oma
        left join tickets_with_fastlane as t
            on oma.organization_id = t.organization_id
    where t.created_at < oma.analysed_month
    group by t.organization_id, oma.analysed_month
),

client_email_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        avg(case when e.email_sent_at >= (oma.analysed_month - interval '1 month') and e.has_opened then 1 else 0 end)
            as emails_open_rate_client_1_month,
        avg(case when e.email_sent_at >= (oma.analysed_month - interval '3 months') and e.has_opened then 1 else 0 end)
            as emails_open_rate_client_3_months
    from
        org_monthly_analysis as oma
        left join {{ ref('int_emails') }} as e
            on oma.organization_id = e.last_organization_id
    where
        e.email_sent_at < oma.analysed_month
        and e.profile_type = 'client'
    group by oma.organization_id, oma.analysed_month
),

contractors_email_metrics as (
    select
        oma.organization_id,
        oma.analysed_month,
        avg(case when e.email_sent_at >= (oma.analysed_month - interval '1 month') and e.has_opened then 1 else 0 end)
            as emails_open_rate_contractors_1_month,
        avg(case when e.email_sent_at >= (oma.analysed_month - interval '3 months') and e.has_opened then 1 else 0 end)
            as emails_open_rate_contractors_3_months
    from
        org_monthly_analysis as oma
        left join {{ ref('int_emails') }} as e
            on oma.organization_id = e.last_organization_id
    where
        e.email_sent_at < oma.analysed_month
        and e.profile_type = 'contractor'
    group by oma.organization_id, oma.analysed_month
),

gainsight_metrics as (
-- The fields in this CTE still use "Vitally" in their names for legacy reasons,
-- but the data is now sourced from Gainsight.
    select
        gs_task.organization_id,
        oma.analysed_month,
        sum(case
            when gs_task.created_date >= (oma.analysed_month - interval '1 month') then 1
            else 0
        end) as vitally_tasks_created_1_month,
        sum(case
            when gs_task.created_date >= (oma.analysed_month - interval '3 months') then 1
            else 0
        end) as vitally_tasks_created_3_months,
        null as vitally_notes_created_1_month,
        null as vitally_notes_created_3_months
    from
        org_monthly_analysis as oma
        left join {{ ref('int_gainsight_task') }} as gs_task
            on oma.organization_id = gs_task.organization_id
    where gs_task.created_date < oma.analysed_month
    group by gs_task.organization_id, oma.analysed_month
),

final as (
    select
        oma.unique_key,
        oma.organization_id,
        oma.analysed_month,

        -- Boolean flags
        coalesce(oma.is_under_500_usd, false) as is_under_500_usd,
        coalesce(oma.has_high_risk_competitor, false) as has_high_risk_competitor,
        coalesce(oma.is_protected_client, false) as is_protected_client,
        coalesce(oma.is_golden_organization, false) as is_golden_organization,
        coalesce(oma.had_escalations_previous_month, false) as had_escalations_previous_month,
        coalesce(oma.had_escalations_3m_ago, false) as had_escalations_3m_ago,
        coalesce(oma.has_order_form, false) as has_order_form,
        coalesce(oma.is_high_growth_client_3m_based_on_initial_segment, false) as is_high_growth_client_3m_based_on_initial_segment,
        coalesce(oma.is_high_growth_client_3m_based_on_final_segment, false) as is_high_growth_client_3m_based_on_final_segment,
        coalesce(oma.is_high_growth_client_6m_based_on_initial_segment, false) as is_high_growth_client_6m_based_on_initial_segment,
        coalesce(oma.is_high_growth_client_6m_based_on_final_segment, false) as is_high_growth_client_6m_based_on_final_segment,
        coalesce(oma.is_high_growth_client_12m_based_on_initial_segment, false) as is_high_growth_client_12m_based_on_initial_segment,
        coalesce(oma.is_high_growth_client_12m_based_on_final_segment, false) as is_high_growth_client_12m_based_on_final_segment,
        coalesce(oma.is_deel_advocate, false) as is_deel_advocate,
        coalesce(oma.is_payspace_organization, false) as is_payspace_organization,
        coalesce(oma.was_payspace_organization_2m, false) as was_payspace_organization_2m,
        coalesce(oma.was_payspace_organization_12m, false) as was_payspace_organization_12m,

        -- Engagement categories
        coalesce(oma.saas_revenue_activity_type, 'Unknown') as saas_revenue_activity_type,
        coalesce(oma.client_engagement_status, 'Unknown') as client_engagement_status,
        coalesce(oma.client_engagement_status_2m, 'Unknown') as client_engagement_status_2m,
        coalesce(oma.csm_engagement_framework_status, 'Unknown') as csm_engagement_framework_status,
        coalesce(oma.csm_engagement_framework_status_2m, 'Unknown') as csm_engagement_framework_status_2m,
        coalesce(oma.engagement_strength, 'Unknown') as engagement_strength,
        coalesce(oma.engagement_strength_2m, 'Unknown') as engagement_strength_2m,

        -- Product categorical
        coalesce(oma.saas_generating_primary_product_codes, 'Unknown') as saas_generating_primary_product_codes,

        -- Revenues
        coalesce(oma.revenue_usd, 0) as revenue_usd,
        coalesce(oma.revenue_usd_1m, 0) as revenue_usd_1m,
        coalesce(oma.saas_revenue_usd, 0) as saas_revenue_usd,
        coalesce(oma.saas_revenue_usd_1m, 0) as saas_revenue_usd_1m,

        -- Numeric engagement / scores
        coalesce(oma.mrr_expanded_yoy, 0) as mrr_expanded_yoy,
        coalesce(oma.mrr_cross_sell_yoy, 0) as mrr_cross_sell_yoy,
        coalesce(oma.mrr_mom, 0) as mrr_mom,
        coalesce(oma.mrr_contracted_yoy, 0) as mrr_contracted_yoy,
        coalesce(oma.mrr_new_mom, 0) as mrr_new_mom,
        coalesce(oma.mrr_expanded_mom, 0) as mrr_expanded_mom,
        coalesce(oma.mrr_contracted_mom, 0) as mrr_contracted_mom,

        coalesce(oma.engagement_window_length, 0) as engagement_window_length,
        coalesce(oma.csm_engagement_framework_score, 0) as csm_engagement_framework_score,
        coalesce(oma.csm_engagement_framework_score_2m, 0) as csm_engagement_framework_score_2m,
        coalesce(oma.days_since_last_activity, 0) as days_since_last_activity,
        coalesce(oma.days_since_last_non_email_activity, 0) as days_since_last_non_email_activity,
        coalesce(oma.data_score, 0) as data_score,
        coalesce(oma.data_score_2m, 0) as data_score_2m,
        coalesce(oma.risk_score, 0) as risk_score,
        coalesce(oma.risk_score_2m, 0) as risk_score_2m,
        coalesce(oma.consolidation_score, 0) as consolidation_score,
        coalesce(oma.consolidation_score_2m, 0) as consolidation_score_2m,
        coalesce(oma.tech_stack_score, 0) as tech_stack_score,
        coalesce(oma.tech_stack_score_2m, 0) as tech_stack_score_2m,
        coalesce(oma.total_golden_points, 0) as total_golden_points,
        coalesce(oma.golden_threshold, 0) as golden_threshold,
        coalesce(oma.num_saas_generating_primary_products, 0) as num_saas_generating_primary_products,
        coalesce(oma.workers_active_start_of_month, 0) as workers_active_start_of_month,
        coalesce(oma.churned_long, false) as churned_long,
        -- Company and entities
        coalesce(org.domain, 'Unknown') as org_domain,
        coalesce(org.type, 'Unknown') as org_type,
        coalesce(org.company_size_segment, 'Unknown') as org_size_segment,
        coalesce(org.industry, 'Unknown') as org_industry,
        coalesce(org.billing_country_code, 'Unknown') as billing_country_code,
        coalesce(datediff('month', org.first_payment_date, oma.analysed_month), 0) as months_since_first_payment,
        coalesce(datediff('month', org.created_at, oma.analysed_month), 0) as months_since_creation,
        coalesce(enriched_org.segment_enriched, 'Unknown') as segment_enriched,
        coalesce(enriched_org.company_size_segment, 'Unknown') as company_size_segment,
        coalesce(enriched_org.hq_country_iso_2_enriched, 'Unknown') as hq_country_iso_2_enriched,
        coalesce(enriched_org.industry_enriched, 'Unknown') as industry_enriched,
        coalesce(le.total_entities, 0) as total_entities,
        coalesce(le.total_company_entities, 0) as total_company_entities,
        coalesce(le.total_entities_with_registration, 0) as total_entities_with_registration,
        -- Invoices
        coalesce(datediff('month', invm.first_invoice_paid_at, oma.analysed_month), 0) as month_tenure,
        coalesce(datediff('day', invm.last_invoice_paid_at, oma.analysed_month), 0) as days_since_last_invoice_paid,
        coalesce(invm.total_invoices, 0) as total_invoices,
        coalesce(invm.invoices_paid_lag_1, 0) as invoices_paid_lag_1,
        coalesce(invm.invoices_paid_lag_2, 0) as invoices_paid_lag_2,
        coalesce(invm.invoices_paid_lag_3, 0) as invoices_paid_lag_3,
        coalesce(invm.invoices_paid_3_months, 0) as invoice_paid_3_months,
        coalesce(invm.invoices_paid_6_months, 0) as invoices_paid_6_months,
        coalesce(invm.invoices_paid_12_months, 0) as invoices_paid_12_months,
        coalesce(invm.real_invoices_amount_lag_1, 0) as real_invoices_amount_lag_1,
        coalesce(invm.real_invoices_amount_lag_2, 0) as real_invoices_amount_lag_2,
        coalesce(invm.real_invoices_amount_lag_3, 0) as real_invoices_amount_lag_3,
        coalesce(invm.real_invoices_amount_3_months, 0) as real_invoices_amount_3_months,
        coalesce(invm.real_invoices_amount_6_months, 0) as real_invoices_amount_6_months,
        coalesce(invm.real_invoices_amount_12_months, 0) as real_invoices_amount_12_months,
        coalesce(invm.deel_invoices_amount_3_months, 0) as deel_invoices_amount_3_months,
        coalesce(invm.deel_invoices_amount_6_months, 0) as deel_invoices_amount_6_months,
        coalesce(invm.deel_invoices_amount_12_months, 0) as deel_invoices_amount_12_months,
        -- Revenue
        coalesce(revm.total_saas_rev_usd_lag_1, 0) as total_saas_rev_usd_lag_1,
        coalesce(revm.total_saas_rev_usd_lag_2, 0) as total_saas_rev_usd_lag_2,
        coalesce(revm.total_saas_rev_usd_lag_3, 0) as total_saas_rev_usd_lag_3,
        coalesce(revm.total_saas_rev_usd_3_months, 0) as total_saas_rev_usd_3_months,
        coalesce(revm.total_saas_rev_usd_6_months, 0) as total_saas_rev_usd_6_months,
        coalesce(revm.total_saas_rev_usd_12_months, 0) as total_saas_rev_usd_12_months,
        -- Active contracts
        coalesce(acm.total_contracts, 0) as total_contracts,
        coalesce(acm.avg_contract_days_to_deactivation, 30) as avg_contract_days_to_deactivation,
        coalesce(acm.max_contract_days_to_deactivation, 30) as max_contract_days_to_deactivation,
        coalesce(acm.months_since_first_active_contract_activated, 0) as months_since_first_active_contract_activated,
        coalesce(acm.months_since_last_active_contract_activated, 0) as months_since_last_active_contract_activated,
        coalesce(acm.active_payable_contracts, 0) as active_payable_contracts,
        coalesce(acm.active_non_payable_contracts, 0) as active_non_payable_contracts,
        coalesce(acm.active_payable_last_month_contracts, 0) as active_payable_last_month_contracts,
        coalesce(acm.active_non_payable_last_month_contracts, 0) as active_non_payable_last_month_contracts,
        coalesce(acm.active_ic_contracts, 0) as active_ic_contracts,
        coalesce(acm.active_eor_contracts, 0) as active_eor_contracts,
        coalesce(acm.active_gp_contracts, 0) as active_gp_contracts,
        coalesce(acm.active_hris_contracts, 0) as active_hris_contracts,
        coalesce(acm.active_peo_contracts, 0) as active_peo_contracts,
        coalesce(acm.active_shield_contracts, 0) as active_shield_contracts,
        coalesce(acm.contracts_daily_frequency, 0) as contracts_daily_frequency,
        coalesce(acm.contracts_weekly_frequency, 0) as contracts_weekly_frequency,
        coalesce(acm.contracts_semimonthly_frequency, 0) as contracts_semimonthly_frequency,
        coalesce(acm.contracts_monthly_frequency, 0) as contracts_monthly_frequency,
        coalesce(acm.contracts_other_frequency, 0) as contracts_other_frequency,
        coalesce(acml.total_contracts, 0) as total_contracts_lag_3,
        coalesce(acml.active_ic_contracts, 0) as active_ic_contracts_lag_3,
        coalesce(acml.active_eor_contracts, 0) as active_eor_contracts_lag_3,
        coalesce(acml.active_gp_contracts, 0) as active_gp_contracts_lag_3,
        coalesce(acml.active_hris_contracts, 0) as active_hris_contracts_lag_3,
        coalesce(acml.active_peo_contracts, 0) as active_peo_contracts_lag_3,
        coalesce(acml.active_shield_contracts, 0) as active_shield_contracts_lag_3,
        -- Contracts created
        coalesce(datediff('day', com.last_contract_created_at, oma.analysed_month), 0) as days_since_last_contract_created,
        coalesce(com.contracts_created_1_month, 0) as contracts_created_1_month,
        coalesce(com.contracts_created_lag_2, 0) as contracts_created_lag_2,
        coalesce(com.contracts_created_lag_3, 0) as contracts_created_lag_3,
        coalesce(com.contracts_created_3_months, 0) as contracts_created_3_months,
        coalesce(com.contracts_created_6_months, 0) as contracts_created_6_months,
        coalesce(com.contracts_created_12_months, 0) as contracts_created_12_months,
        coalesce(com.eor_contracts_created_1_month, 0) as eor_contracts_created_1_month,
        coalesce(com.eor_contracts_created_3_months, 0) as eor_contracts_created_3_months,
        coalesce(com.eor_contracts_created_6_months, 0) as eor_contracts_created_6_months,
        coalesce(com.eor_contracts_created_12_months, 0) as eor_contracts_created_12_months,
        -- Teams
        coalesce(datediff('day', tem.last_team_created_at, oma.analysed_month), 0) as days_since_last_team_created,
        coalesce(tem.total_teams, 0) as total_teams,
        coalesce(tem.total_teams_with_autopay, 0) as total_teams_with_autopay,
        coalesce(tem.teams_created_lag_1, 0) as teams_created_lag_1,
        coalesce(tem.teams_created_lag_2, 0) as teams_created_lag_2,
        coalesce(tem.teams_created_lag_3, 0) as teams_created_lag_3,
        coalesce(tem.teams_created_3_months, 0) as teams_created_3_months,
        coalesce(tem.teams_created_6_months, 0) as teams_created_6_months,
        coalesce(tem.teams_created_12_months, 0) as teams_created_12_months,
        -- Profiles
        coalesce(datediff('day', prom.last_profile_created_at, oma.analysed_month), 0) as days_since_last_profile_created,
        coalesce(prom.total_profiles, 0) as total_profiles,
        coalesce(prom.total_kyc_profiles, 0) as total_kyc_profiles,
        coalesce(prom.total_blocked_profiles, 0) as total_blocked_profiles,
        coalesce(prom.profiles_created_lag_1, 0) as profiles_created_lag_1,
        coalesce(prom.profiles_created_lag_2, 0) as profiles_created_lag_2,
        coalesce(prom.profiles_created_lag_3, 0) as profiles_created_lag_3,
        coalesce(prom.profiles_created_3_months, 0) as profiles_created_3_months,
        coalesce(prom.profiles_created_6_months, 0) as profiles_created_6_months,
        coalesce(prom.profiles_created_12_months, 0) as profiles_created_12_months,
        -- CSAT
        coalesce(csm.csat_reviews_lag_1, 0) as csat_reviews_lag_1,
        coalesce(csm.csat_reviews_lag_2, 0) as csat_reviews_lag_2,
        coalesce(csm.csat_reviews_lag_3, 0) as csat_reviews_lag_3,
        coalesce(csm.csat_reviews_score_lag_1, 0) as csat_reviews_score_lag_1,
        coalesce(csm.csat_reviews_score_lag_2, 0) as csat_reviews_score_lag_2,
        coalesce(csm.csat_reviews_score_lag_3, 0) as csat_reviews_score_lag_3,
        -- Workflow
        coalesce(wfm.total_active_workflows, 0) as total_active_workflows,
        -- Integrations
        coalesce(aim.count_active_ats_integrations, 0) as count_active_ats_integrations,
        coalesce(aim.count_active_bookkeeping_integrations, 0) as count_active_bookkeeping_integrations,
        coalesce(aim.count_active_calendar_integrations, 0) as count_active_calendar_integrations,
        coalesce(aim.count_active_company_communications_integrations, 0) as count_active_company_communications_integrations,
        coalesce(aim.count_active_expense_management_integrations, 0) as count_active_expense_management_integrations,
        coalesce(aim.count_active_hris_integrations, 0) as count_active_hris_integrations,
        coalesce(aim.count_active_sso_integrations, 0) as count_active_sso_integrations,
        coalesce(ais.total_synced_integrations, 0) as total_synced_accounting_integrations,
        coalesce(ais.total_synced_contractors, 0) as total_synced_accounting_contractors,
        coalesce(his.total_synced_integrations, 0) as total_synced_hr_integrations,
        coalesce(his.total_synced_contractors, 0) as total_synced_hr_contractors,
        -- Support tickets
        coalesce(stm.tickets_created_1_month, 0) as tickets_created_1_month,
        coalesce(stm.tickets_created_3_months, 0) as tickets_created_3_months,
        coalesce(stm.avg_sentiment_1_month, 0.21) as avg_sentiment_1_month,
        coalesce(stm.avg_sentiment_3_months, 0.21) as avg_sentiment_3_months,
        coalesce(stm.avg_user_csat_score_1_month, 4.5) as avg_user_csat_score_1_month,
        coalesce(stm.avg_user_csat_score_3_months, 4.5) as avg_user_csat_score_3_months,
        coalesce(stm.avg_wait_times_1_month, 0.9) as avg_wait_times_1_month,
        coalesce(stm.avg_wait_times_3_months, 0.9) as avg_wait_times_3_months,
        coalesce(stfm.tickets_fastlane_created_1_month, 0) as tickets_fastlane_created_1_month,
        coalesce(stfm.tickets_fastlane_created_3_months, 0) as tickets_fastlane_created_3_months,
        coalesce(stom.tickets_onboarding_created_1_month, 0) as tickets_onboarding_created_1_month,
        coalesce(stom.tickets_onboarding_created_3_months, 0) as tickets_onboarding_created_3_months,
        coalesce(stom.avg_sentiment_onboarding_1_month, 0.21) as avg_sentiment_onboarding_1_month,
        coalesce(stom.avg_sentiment_onboarding_3_months, 0.21) as avg_sentiment_onboarding_3_months,
        coalesce(stom.avg_user_csat_score_onboarding_1_month, 4.5) as avg_user_csat_score_onboarding_1_month,
        coalesce(stom.avg_user_csat_score_onboarding_3_months, 4.5) as avg_user_csat_score_onboarding_3_months,
        coalesce(stpm.tickets_payroll_created_1_month, 0) as tickets_payroll_created_1_month,
        coalesce(stpm.tickets_payroll_created_3_months, 0) as tickets_payroll_created_3_months,
        coalesce(stpm.avg_sentiment_payroll_1_month, 0.21) as avg_sentiment_payroll_1_month,
        coalesce(stpm.avg_sentiment_payroll_3_months, 0.21) as avg_sentiment_payroll_3_months,
        coalesce(stpm.avg_user_csat_score_payroll_1_month, 4.5) as avg_user_csat_score_payroll_1_month,
        coalesce(stpm.avg_user_csat_score_payroll_3_months, 4.5) as avg_user_csat_score_payroll_3_months,
        -- Vitally
        coalesce(gsm.vitally_tasks_created_1_month, 0) as vitally_tasks_created_1_month,
        coalesce(gsm.vitally_tasks_created_3_months, 0) as vitally_tasks_created_3_months,
        coalesce(gsm.vitally_notes_created_1_month, 0) as vitally_notes_created_1_month,
        coalesce(gsm.vitally_notes_created_3_months, 0) as vitally_notes_created_3_months,
        -- Emails
        coalesce(clem.emails_open_rate_client_1_month, 0) as emails_open_rate_client_1_month,
        coalesce(clem.emails_open_rate_client_3_months, 0) as emails_open_rate_client_3_months,
        coalesce(coem.emails_open_rate_contractors_1_month, 0) as emails_open_rate_contractors_1_month,
        coalesce(coem.emails_open_rate_contractors_3_months, 0) as emails_open_rate_contractors_3_months

    from
        org_monthly_analysis as oma
        left join {{ ref('base_organization') }} as org
            on oma.organization_id = org.organization_id
        left join {{ ref('int_account_enriched') }} as enriched_org
            on
                oma.organization_id = enriched_org.organization_id
                and enriched_org.organization_id is not null
        left join legal_entities as le
            on
                oma.organization_id = le.organization_id
                and oma.analysed_month = le.analysed_month
        left join invoice_metrics as invm
            on
                oma.organization_id = invm.organization_id
                and oma.analysed_month = invm.analysed_month
        left join revenue_metrics as revm
            on
                oma.organization_id = revm.organization_id
                and oma.analysed_month = revm.analysed_month
        left join active_contracts_metrics as acm
            on
                oma.organization_id = acm.organization_id
                and oma.analysed_month = acm.analysed_month
        left join active_contracts_metrics as acml
            on
                oma.organization_id = acml.organization_id
                and acml.analysed_month = oma.analysed_month - interval '3 months'
        left join contract_created_metrics as com
            on
                oma.organization_id = com.organization_id
                and oma.analysed_month = com.analysed_month
        left join team_metrics as tem
            on
                oma.organization_id = tem.organization_id
                and oma.analysed_month = tem.analysed_month
        left join profile_metrics as prom
            on
                oma.organization_id = prom.organization_id
                and oma.analysed_month = prom.analysed_month
        left join csat_metrics as csm
            on
                oma.organization_id = csm.organization_id
                and oma.analysed_month = csm.analysed_month
        left join workflow_metrics as wfm
            on
                oma.organization_id = wfm.organization_id
                and oma.analysed_month = wfm.analysed_month
        left join active_integrations_metrics as aim
            on
                oma.organization_id = aim.organization_id
                and oma.analysed_month = aim.analysed_month
        left join accounting_integrations_synced as ais
            on
                oma.organization_id = ais.organization_id
                and oma.analysed_month = ais.analysed_month
        left join hr_integrations_synced as his
            on
                oma.organization_id = his.organization_id
                and oma.analysed_month = his.analysed_month
        left join support_tickets_metrics as stm
            on
                oma.organization_id = stm.organization_id
                and oma.analysed_month = stm.analysed_month
        left join support_tickets_fastlane_metrics as stfm
            on
                oma.organization_id = stfm.organization_id
                and oma.analysed_month = stfm.analysed_month
        left join support_tickets_onboarding_metrics as stom
            on
                oma.organization_id = stom.organization_id
                and oma.analysed_month = stom.analysed_month
        left join support_tickets_payroll_metrics as stpm
            on
                oma.organization_id = stpm.organization_id
                and oma.analysed_month = stpm.analysed_month
        left join gainsight_metrics as gsm
            on
                oma.organization_id = gsm.organization_id
                and oma.analysed_month = gsm.analysed_month
        left join client_email_metrics as clem
            on
                oma.organization_id = clem.organization_id
                and oma.analysed_month = clem.analysed_month
        left join contractors_email_metrics as coem
            on
                oma.organization_id = coem.organization_id
                and oma.analysed_month = coem.analysed_month
)

select *
from final
