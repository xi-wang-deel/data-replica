-- cs_activity_monthly.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily'],
    enabled = false
  )
}}


with date_base as ( -- import date values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date <= current_date
),

--------------------
----------- To do: move this outside cs_activity_monthly model
organization as (
    select
        organization_id,
        name
    from {{ ref('base_organization') }}
),

gs_company as (
    select
        organization_id,
        gs_company_id
    from {{ ref('stg_gainsight_deel__company') }}
),
--------------------

-- Importing CTEs for different activity models

---------- Salesforce Assigment CTE
cs_assignments_monthly as (
    select *
    from {{ ref('int_cs_assignments_monthly') }}
),
--------------------

---------- Gainsight CTES -- Todo: Should we move all gainsight imported CTEs to a single int file for importing?
call_to_action_daily as (
    select *
    from {{ ref('int_call_to_action_daily') }}
),

activity_timeline_daily as (
    select *
    from {{ ref('int_activity_timeline_daily') }}
),

success_plan_daily as (
    select *
    from {{ ref('int_success_plan_daily') }}
),
--------------------

contracts_activity as (
    select
        cd.*,
        cam.account_csm_id as sf_owner_id
    from {{ ref('int_contract_activity_daily') }} as cd
        left join cs_assignments_monthly as cam -- move join upstream
            on
                date_trunc(month, cd.date) = cam.date
                and cd.organization_id = cam.organization_id
),
--------------------

---------- Revenue / Retention CTEs -- Todo: Review the monthly revenue model and define a SSOT / company KPIs - this falls into CORE development
revenue_monthly as (
    select
        rm.*,
        rm.month_date as date,
        cam.account_csm_id as sf_owner_id
    from {{ ref('int_organization_revenues_monthly') }} as rm
        left join cs_assignments_monthly as cam -- move join upstream
            on
                rm.month_date = cam.date
                and rm.organization_id = cam.organization_id
),

churn_and_retention as (
    select
        cr.*,
        cam.account_csm_id as sf_owner_id
    from {{ ref('int_churn_and_retention') }} as cr
        left join cs_assignments_monthly as cam -- move join upstream
            on
                cr.analysed_month = cam.date
                and cr.organization_id = cam.organization_id
),
--------------------

---------- MISC CTEs
csat_typeform_daily as (
    select *
    from {{ ref('int_csat_typeform_daily') }}
    where endpoint in ('dMKUxHlw', 'fiTacGjM', 'dkXv5BrB', 'Stclo3y1')
),

salesforce_user as ( -- Todo: remove this join from this file and place it upstream
    select
        user_id as sf_user_id,
        email
    from {{ ref('int_salesforce_users_daily') }}
    where
        email is not null
        and partition_date = max_partition_date
),

jira_escalations_daily as (
    select
        ji.created_at::date as date,
        ji.opsf_org_id as organization_id,
        su.sf_user_id as salesforce_reporter_id,
        ji.reporter_email,
        count(distinct ji.issue_id) as jira_cs_esc_total,
        count(distinct iff(ji.opsf_churn_risk_score = 'High', ji.issue_id, null)) as jira_cs_esc_high,
        count(distinct iff(ji.opsf_churn_risk_score = 'Medium', ji.issue_id, null)) as jira_cs_esc_med,
        count(distinct iff(ji.opsf_churn_risk_score = 'Low', ji.issue_id, null)) as jira_cs_esc_low,
        avg(ji.days_to_resolution) as jira_cs_esc_avg_days_to_resolution
    from {{ ref('int_jira_deel__issues') }} as ji
        left join salesforce_user as su
            on ji.reporter_email = su.email
    where
        ji.issue_type in ('Client Escalation', 'Scale Client Escalations')
        and ji.project_key = 'POST'
    group by 1, 2, 3, 4
),

golden_deel_history as (
    select
        gd.*,
        cam.account_csm_id as sf_owner_id
    from {{ ref('int_golden_deel_history_deduped') }} as gd
        left join cs_assignments_monthly as cam -- move join upstream?
            on
                date_trunc(month, gd.observed_date::date) = cam.date
                and gd.organization_id = cam.organization_id
),
--------------------

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id,
        sf_owner_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from call_to_action_daily
    group by 1, 2

    union all

    select
        organization_id,
        sf_owner_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from activity_timeline_daily
    group by 1, 2

    union all

    select
        organization_id,
        sf_owner_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from success_plan_daily
    group by 1, 2

    union all

    select
        organization_id,
        sf_manager_id as sf_owner_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from csat_typeform_daily
    group by 1, 2

    union all

    select
        organization_id,
        account_csm_id as sf_owner_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from cs_assignments_monthly
    group by 1, 2

    union all

    select
        organization_id,
        account_onboarding_manager_id as sf_owner_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from cs_assignments_monthly
    group by 1, 2

    union all

    select
        organization_id,
        salesforce_reporter_id as sf_owner_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from jira_escalations_daily
    group by 1, 2

    union all

    select
        organization_id,
        sf_owner_id,
        min(analysed_month)::date as start_date,
        max(analysed_month)::date as end_date
    from churn_and_retention
    group by 1, 2

    union all

    select
        organization_id,
        sf_owner_id,
        min(month_date)::date as start_date,
        max(month_date)::date as end_date
    from revenue_monthly
    group by 1, 2

    union all

    select
        organization_id,
        sf_owner_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from contracts_activity
    group by 1, 2

    union all

    select
        organization_id,
        sf_owner_id,
        min(observed_date::date)::date as start_date,
        max(observed_date::date)::date as end_date
    from golden_deel_history
    group by 1, 2
),

combined_org_ranges as ( -- get start and end date per org per - used in date spine (truncate by month as this is a monthly model)
    select
        organization_id,
        sf_owner_id,
        date_trunc(month, min(start_date))::date as start_date,
        date_trunc(month, max(end_date))::date as end_date
    from active_org_ranges
    group by 1, 2
),

active_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cor.organization_id', 'cor.sf_owner_id']) }} as unique_key,
        d.date,
        cor.organization_id,
        cor.sf_owner_id,
        gc.gs_company_id,
        o.name as organization_name
    from
        date_base as d
        inner join combined_org_ranges as cor
            on d.date between cor.start_date and cor.end_date
            -- use start and end date so that we have a record for each day in between
        left join organization as o
            on cor.organization_id = o.organization_id
        left join gs_company as gc
            on cor.organization_id = gc.organization_id
),

activity_timeline_daily_agg as ( -- aggregate and define KPIs for organization activity timelines in gainsight
    select
        date_trunc(month, date) as date,
        organization_id,
        sf_owner_id,
        count(distinct iff(is_act_client_business_reviews = true, activity_timeline_id, null)) as act_client_business_reviews,
        count(distinct iff(is_act_meetings = true, activity_timeline_id, null)) as act_meetings
    from activity_timeline_daily
    group by 1, 2, 3
),

success_plan_daily_agg as ( -- aggregate and define KPIs for organization success plans in gainsight
    select
        date_trunc(month, date) as date,
        organization_id,
        sf_owner_id,
        count(distinct iff(is_created = true, success_plan_id, null)) as sp_created,
        count(distinct iff(is_open = true and is_month_last_day_or_now = true, success_plan_id, null)) as sp_open,
        count(
            distinct iff(
                (is_open = true or is_closed = true)
                and is_created = false
                and date_part(day, date) = 1, success_plan_id, null
            )
        ) as sp_open_at_start,
        coalesce(sp_created, 0) + coalesce(sp_open_at_start, 0) as sp_expected,
        count(distinct iff(is_due = true and is_month_last_day_or_now = true, success_plan_id, null)) as sp_due,
        count(distinct iff(is_overdue = true and is_month_last_day_or_now = true, success_plan_id, null)) as sp_overdue,
        count(distinct iff(is_closed = true, success_plan_id, null)) as sp_closed
    from success_plan_daily
    group by 1, 2, 3
),

call_to_action_daily_agg as ( -- aggregate and define KPIs for organization calls to actions in gainsight
    select
        date_trunc(month, date) as date,
        organization_id,
        sf_owner_id,
        count(distinct iff(is_created = true, cta_id, null)) as cta_created,
        count(distinct iff(is_open = true and is_month_last_day_or_now = true, cta_id, null)) as cta_open,
        count(
            distinct iff(
                (is_open = true or is_closed = true)
                and is_created = false
                and date_part(day, date) = 1, cta_id, null
            )
        ) as cta_open_at_start,
        coalesce(cta_created, 0) + coalesce(cta_open_at_start, 0) as cta_expected,
        count(distinct iff(is_overdue = true and is_month_last_day_or_now = true, cta_id, null)) as cta_overdue,
        count(distinct iff(is_closed = true, cta_id, null)) as cta_closed,
        count(distinct iff(is_due_month = true, cta_id, null)) as cta_due,
        count(distinct iff(is_due_month = true and is_closed_non_overdue = true, cta_id, null)) as cta_due_closed_non_overdue,
        count(distinct iff(is_due_month = true and is_closed_overdue = true, cta_id, null)) as cta_due_closed_overdue,
        count(distinct iff(is_due_month = true and is_open_non_overdue = true and is_month_last_day_or_now = true, cta_id, null))
            as cta_due_open_non_overdue,
        count(distinct iff(is_due_month = true and is_open_overdue = true and is_month_last_day_or_now = true, cta_id, null)) as cta_due_open_overdue,
        count(distinct iff(is_same_month_created_closed = true, cta_id, null)) as cta_created_closed_same_month,
        avg(days_to_close) as cta_avg_days_to_close
    from call_to_action_daily
    group by 1, 2, 3
),

csm_company_daily_agg as ( -- aggregate and define KPIs for organization csm assignments
    select
        date_trunc(month, date) as date,
        organization_id,
        account_csm_id as sf_csm_id,
        count(distinct iff(is_csm_assigned = true, organization_id, null)) as orgs_assigned_csm
    from cs_assignments_monthly
    group by 1, 2, 3
),

obm_company_daily_agg as ( -- aggregate and define KPIs for organization obm assignments
    select
        date_trunc(month, date) as date,
        organization_id,
        account_onboarding_manager_id as sf_obm_id,
        count(distinct iff(is_obm_assigned = true, organization_id, null)) as orgs_assigned_obm
    from cs_assignments_monthly
    group by 1, 2, 3
),

csat_typeform_daily_agg as ( -- aggregate and define KPIs for organization csat submissions
    select
        date_trunc(month, date) as date,
        organization_id,
        sf_manager_id as sf_owner_id,
        count(distinct survey_id) as csat_submitted_total,
        count(distinct iff(endpoint = 'dMKUxHlw', survey_id, null)) as csat_submitted_csm,
        count(distinct iff(endpoint in ('fiTacGjM', 'dkXv5BrB', 'Stclo3y1'), survey_id, null)) as csat_submitted_obm,
        sum(csat_rate_csm) as csat_rate_csm,
        sum(csat_rate_obm) as csat_rate_obm,
        sum(csat_rate_pim) as csat_rate_pim,
        sum(csat_rate_onboarding) as csat_rate_onboarding
    from csat_typeform_daily
    group by 1, 2, 3
),

jira_escalations_daily_agg as ( -- aggregate and define KPIs for organization JIRA escalations
    select
        date_trunc(month, date) as date,
        organization_id,
        salesforce_reporter_id as sf_owner_id,
        sum(jira_cs_esc_total) as jira_cs_esc_total,
        sum(jira_cs_esc_high) as jira_cs_esc_high,
        sum(jira_cs_esc_med) as jira_cs_esc_med,
        sum(jira_cs_esc_low) as jira_cs_esc_low,
        avg(jira_cs_esc_avg_days_to_resolution) as jira_cs_esc_avg_days_to_resolution
    from jira_escalations_daily
    group by 1, 2, 3
),

contract_termination_daily_agg as ( -- aggregate and define KPIs for organization IC and EOR terminations 
-- To do: think about how to restructure table that can better reflect each product type, for now it's a wide table, each columns represent a metric product split.
    select
        date_trunc(month, date) as date,
        organization_id,
        sf_owner_id,
        count(
            distinct iff(
                is_terminated = true, contract_id, null
            )
        ) as terminations_total,
        count(
            distinct iff(
                contract_type_main = 'eor'
                and is_terminated = true, contract_id, null
            )
        ) as terminations_eor,
        count(
            distinct iff(
                contract_type_main = 'eor'
                and is_termination_addressable = true, contract_id, null
            )
        ) as terminations_eor_addressable,
        count(
            distinct iff(
                contract_type_main = 'ic'
                and coalesce(is_shielded, false) = false
                and is_terminated = true, contract_id, null
            )
        ) as terminations_ic,
        count(
            distinct iff(
                contract_type_main = 'ic'
                and coalesce(is_shielded, false) = false
                and is_termination_addressable = true, contract_id, null
            )
        ) as terminations_ic_addressable,
        count(
            distinct iff(
                contract_type_main = 'ic'
                and is_shielded = true
                and is_terminated = true, contract_id, null
            )
        ) as terminations_shielded,
        count(
            distinct iff(
                contract_type_main = 'ic'
                and is_shielded = true
                and is_termination_addressable = true, contract_id, null
            )
        ) as terminations_shielded_addressable,
        count(
            distinct iff(
                is_termination_addressable = true, contract_id, null
            )
        ) as terminations_total_addressable
    from contracts_activity
    group by 1, 2, 3
),

churn_and_retention_agg as ( -- aggregate and define KPIs for organization Churn metrics
    select
        analysed_month as date,
        organization_id,
        sf_owner_id,
        count(distinct iff(orgs_churned = 1, organization_id, null)) as orgs_churned,
        count(distinct iff(orgs_retained = 1, organization_id, null)) as orgs_retained,
        count(distinct iff(orgs_expected = 1, organization_id, null)) as orgs_expected,
        round(sum(iff(orgs_churned = 1, mrr_no_payment, 0)), 2) as mrr_churned, -- todo: move this to the churn model to define in a single place
        round(sum(mrr_expected), 2) as mrr_expected,
        round(sum(mrr_upsell), 2) as mrr_upsell,
        round(sum(mrr_price_up), 2) as mrr_price_up,
        round(sum(mrr_price_down), 2) as mrr_price_down,
        round(sum(mrr_flat), 2) as mrr_flat,
        round(sum(mrr_at_risk), 2) as mrr_at_risk,
        round(sum(mrr_no_payment), 2) as mrr_no_payment,
        round(sum(mrr_upsell), 2) as mrr_growth,
        round(sum(mrr_no_payment), 2) as mrr_contraction,
        round(sum(mrr_realized), 2) as mrr_realized
    from churn_and_retention
    group by 1, 2, 3
),

contracts_active_agg as (
    select
        date_trunc(month, date) as date,
        organization_id,
        sf_owner_id,
        count(distinct contract_id) as contracts_active_total,
        count(distinct iff(contract_type_main = 'eor', contract_oid, null)) as contracts_active_eor,
        count(
            distinct iff(
                contract_type_main = 'ic'
                and coalesce(is_shielded, false) = false, contract_oid, null
            )
        ) as contracts_active_ic,
        count(
            distinct iff(
                contract_type_main = 'ic'
                and is_shielded = true, contract_oid, null
            )
        ) as contracts_active_shielded,
        count(distinct iff(contract_type_main = 'gp', contract_oid, null)) > 0 as has_active_gp_contracts,
        count(distinct iff(contract_type_main = 'hris', contract_oid, null)) > 0 as has_active_hris_contracts
    from contracts_activity
    where is_active_on_date = true
    group by 1, 2, 3
),

golden_deel_agg as (
    select
        date_trunc(month, observed_date::date) as date,
        organization_id,
        sf_owner_id,
        max(is_golden_organization) as is_golden_organization,
        avg(total_points) as total_points
    from golden_deel_history
    where (last_day(observed_date::date) = observed_date::date or current_date() = observed_date::date)
    group by 1, 2, 3
),

high_growth_orgs as (
    select
        reporting_month,
        organization_id,
        growth_rate_3m,
        growth_rate_6m,
        growth_rate_12m,
        is_high_growth_client_3m_based_on_initial_segment,
        is_high_growth_client_3m_based_on_final_segment,
        is_high_growth_client_6m_based_on_initial_segment,
        is_high_growth_client_6m_based_on_final_segment,
        is_high_growth_client_12m_based_on_initial_segment,
        is_high_growth_client_12m_based_on_final_segment
    from {{ ref('int_high_growth_monthly_activity') }}
),

final as ( -- join all aggregations together and use date spine to represent all months for organization
    select
        acods.unique_key,
        acods.date,
        acods.organization_id::int::text as organization_id,
        acods.sf_owner_id,
        acods.gs_company_id,
        acods.organization_name,

        -- organizations
        csmo.orgs_assigned_csm,
        obmo.orgs_assigned_obm,

        -- success plans
        sp.sp_expected,
        sp.sp_created,
        sp.sp_open,
        sp.sp_due,
        sp.sp_overdue,
        sp.sp_closed,

        -- success growth rates
        hgo.growth_rate_3m,
        hgo.growth_rate_6m,
        hgo.growth_rate_12m,
        hgo.is_high_growth_client_3m_based_on_initial_segment,
        hgo.is_high_growth_client_3m_based_on_final_segment,
        hgo.is_high_growth_client_6m_based_on_initial_segment,
        hgo.is_high_growth_client_6m_based_on_final_segment,
        hgo.is_high_growth_client_12m_based_on_initial_segment,
        hgo.is_high_growth_client_12m_based_on_final_segment,

        -- ctas
        cta.cta_expected,
        cta.cta_created,
        cta.cta_open,
        cta.cta_overdue,
        cta.cta_closed,
        cta.cta_due,
        cta.cta_due_closed_non_overdue,
        cta.cta_due_closed_overdue,
        cta.cta_due_open_non_overdue,
        cta.cta_due_open_overdue,
        cta.cta_avg_days_to_close,
        cta.cta_created_closed_same_month,

        -- activity timeline
        atd.act_client_business_reviews,
        atd.act_meetings,

        -- csat
        csat.csat_submitted_total,
        csat.csat_submitted_obm,
        csat.csat_submitted_csm,
        csat.csat_rate_csm,
        csat.csat_rate_obm,
        csat.csat_rate_pim,
        csat.csat_rate_onboarding,

        -- jira
        je.jira_cs_esc_total,
        je.jira_cs_esc_high,
        je.jira_cs_esc_med,
        je.jira_cs_esc_low,
        je.jira_cs_esc_avg_days_to_resolution,

        -- contracts active
        ca.contracts_active_total,
        ca.contracts_active_eor,
        ca.contracts_active_ic,
        ca.contracts_active_shielded,
        ca.has_active_gp_contracts,
        ca.has_active_hris_contracts,

        -- contract terminations
        ctd.terminations_eor,
        ctd.terminations_eor_addressable,
        ctd.terminations_ic,
        ctd.terminations_ic_addressable,
        ctd.terminations_shielded,
        ctd.terminations_shielded_addressable,
        ctd.terminations_total,
        ctd.terminations_total_addressable,

        -- revenue & retention
        rm.arr_in_usd,
        cr.orgs_churned,
        cr.orgs_expected,
        cr.orgs_retained,
        cr.mrr_expected,
        cr.mrr_upsell,
        cr.mrr_price_up,
        cr.mrr_price_down,
        cr.mrr_flat,
        cr.mrr_at_risk,
        cr.mrr_no_payment,
        cr.mrr_realized,
        cr.mrr_churned,
        cr.mrr_growth,
        cr.mrr_contraction,

        -- golden deel
        gd.is_golden_organization,
        gd.total_points


    from
        active_org_date_spine as acods
        left join success_plan_daily_agg as sp
            on
                acods.date::date = sp.date::date
                and acods.organization_id = sp.organization_id
                and acods.sf_owner_id = sp.sf_owner_id
        left join call_to_action_daily_agg as cta
            on
                acods.date::date = cta.date::date
                and acods.organization_id = cta.organization_id
                and acods.sf_owner_id = cta.sf_owner_id
        left join activity_timeline_daily_agg as atd
            on
                acods.date::date = atd.date::date
                and acods.organization_id = atd.organization_id
                and acods.sf_owner_id = atd.sf_owner_id
        left join csat_typeform_daily_agg as csat
            on
                acods.date::date = csat.date::date
                and acods.organization_id = csat.organization_id
                and acods.sf_owner_id = csat.sf_owner_id
        left join csm_company_daily_agg as csmo
            on
                acods.date::date = csmo.date::date
                and acods.organization_id = csmo.organization_id
                and acods.sf_owner_id = csmo.sf_csm_id
        left join obm_company_daily_agg as obmo
            on
                acods.date::date = obmo.date::date
                and acods.organization_id = obmo.organization_id
                and acods.sf_owner_id = obmo.sf_obm_id
        left join jira_escalations_daily_agg as je
            on
                acods.date::date = je.date::date
                and acods.organization_id = je.organization_id
                and acods.sf_owner_id = je.sf_owner_id
        left join contract_termination_daily_agg as ctd
            on
                acods.date::date = ctd.date::date
                and acods.organization_id = ctd.organization_id
                and acods.sf_owner_id = ctd.sf_owner_id
        left join churn_and_retention_agg as cr
            on
                acods.date::date = cr.date::date
                and acods.organization_id = cr.organization_id
                and acods.sf_owner_id = cr.sf_owner_id
        left join contracts_active_agg as ca
            on
                acods.date::date = ca.date::date
                and acods.organization_id = ca.organization_id
                and acods.sf_owner_id = ca.sf_owner_id
        left join revenue_monthly as rm -- this is not aggregated as we build at the monthly grain in the int_ file
            on
                acods.date::date = rm.date::date
                and acods.organization_id = rm.organization_id
                and acods.sf_owner_id = rm.sf_owner_id
        left join golden_deel_agg as gd
            on
                acods.date::date = gd.date::date
                and acods.organization_id = gd.organization_id
                and acods.sf_owner_id = gd.sf_owner_id
        left join high_growth_orgs as hgo
            on
                acods.date::date = hgo.reporting_month
                and acods.organization_id = hgo.organization_id
)

select *
from final
