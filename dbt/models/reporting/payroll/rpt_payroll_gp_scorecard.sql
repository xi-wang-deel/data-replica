-- rpt_payroll_gp_scorecard.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'payroll',
        unique_key = 'month',
        tags = ['bi_daily']
    )
}}

with date_spine as (
    select distinct date_trunc(month, date) as month
    from {{ ref('dim_date') }}
    where date between to_date('2023-06-01') and current_date()
),

revenue as (
    select
        date_trunc(month, r.revenue_date) as month,
        sum(r.revenue_in_usd) as revenue_usd
    from {{ ref('fact_revenues') }} as r
        left join {{ ref('dim_revenue_stream') }} as s
            on r.revenue_stream_id = s.revenue_stream_id
    where
        s.revenue_category = 'Global payroll'
        and r.revenue_date >= '2023-06-01'
    group by 1
),

closed_won as (
    select
        date_trunc(month, closed_won_date) as month,
        count(distinct opportunity_id) as closed_won
    from {{ ref('salesforce_opportunities') }}
    where
        gp_quantity is not null
        and product_code_list not like '%|%'
        and closed_won_date >= '2023-06-01'
    group by 1
),

onboarding as (
    select
        date_trunc(month, first_payroll_cycle_generated_at) as month,
        avg(time_to_onboard_client_days) as avg_days_to_onboard,
        median(time_to_onboard_client_days) as median_days_to_onboard
    from {{ ref('fact_gp_organization') }}
    where
        time_to_onboard_client_days > 0
        and first_payroll_cycle_generated_at >= '2023-06-01'
    group by 1
),

active_entities_contracts as (
    select
        date_trunc(month, activity_date) as month,
        count(distinct payroll_legal_entity_id) as active_entities,
        count(distinct contract_oid) as active_contracts
    from {{ ref('fact_gp_employments_activity') }}
    where
        (is_parallel_payroll is null or is_parallel_payroll = false)
        and activity_date >= '2023-06-01'
    group by 1
),

churned as (
    select
        date_trunc(month, a.activity_date) as month,
        count(distinct a.payroll_legal_entity_id) as churned_entities
    from {{ ref('fact_gp_employments_activity') }} as a
        left join {{ ref('dim_organization') }} as o
            on a.organization_id = o.organization_id
    where
        (o.is_churn = true or o.is_organization_churned_vitally = true)
        and a.activity_date >= '2023-06-01'
    group by 1
),

time_to_run_payroll as (
    select
        date_trunc(month, cycle_start_date) as month,
        avg(datediff(day, first_payroll_submitted_at, first_payroll_approved_at)) as days_to_process_payroll
    from {{ ref('fact_payroll_cycles') }}
    where
        cycle_start_date between '2023-06-01' and current_date()
        and experience_type = 'GP'
    group by 1
),

cycle_published as (
    select
        date_trunc(month, cycle_start_date) as month,
        count(distinct payroll_event_id) as pay_cycles,
        count(distinct iff(payslip_publishing_status in ('on-time', 'early'), payroll_event_id, null)) as published_ontime_cycles,
        count(distinct iff(first_payslip_published_at is not null, payroll_event_id, null)) as published_cycles,
        count(distinct iff(payslip_publishing_status in ('on-time', 'early'), payroll_event_id, null))
        / count(distinct payroll_event_id) as published_ontime_rate,
        count(distinct iff(first_payslip_published_at is not null, payroll_event_id, null))
        / count(distinct payroll_event_id) as cycle_published_rate
    from {{ ref('fact_payroll_cycles') }}
    where
        cycle_start_date between '2023-06-01' and current_date()
        and experience_type = 'GP'
    group by 1
),

l1_chatload as (
    select
        date_trunc(month, t.created_at) as month,
        count(distinct t.ticket_id) as l1_chatload
    from {{ ref('zendesk_support_deel__tickets') }} as t
        left join {{ ref('zendesk_support_deel__groups') }} as g
            on t.group_id = g.group_id
    where
        t.domain_product_team_mapping = 'Global Payroll'
        and t.domain_product_team_mapping not ilike '%peo%'
        and t.domain_product_team_mapping not ilike '%eor%'
        and g.name ilike '%L1%'
        and t.created_at >= '2023-06-01'
    group by 1
),

jira_tickets as (
    select
        date_trunc(month, created_at) as month,
        count(distinct case when project_key = 'OSHD' and oshd_request_type2 = 'Global Payroll Bugs' then issue_id end) as oshd_tickets,
        count(distinct case when project_key = 'RR' and rr_team in ('Global Payroll', 'GP & US Embedded Payroll Business Unit') then issue_id end)
            as risks_tickets,
        count(
            distinct case
                when
                    project_key = 'POST'
                    and issue_type = 'Success Ops Feedback'
                    and rr_department = 'Product'
                    and opsf_business_unit = 'Global Payroll (Non-US)'
                    then issue_id
            end
        ) as issues_tickets,
        count(
            distinct case
                when
                    project_key = 'POST'
                    and issue_type = 'Client Escalation'
                    and rr_department = 'Product'
                    and opsf_business_unit = 'Global Payroll (Non-US)'
                    then issue_id
            end
        ) as escalation_tickets,
        avg(case when project_key = 'RR' and rr_team in ('Global Payroll', 'GP & US Embedded Payroll Business Unit') then hours_to_resolution end)
            as avg_risks_resolution_hours,
        avg(
            case
                when
                    project_key = 'POST'
                    and issue_type = 'Success Ops Feedback'
                    and rr_department = 'Product'
                    and opsf_business_unit = 'Global Payroll (Non-US)'
                    then hours_to_resolution
            end
        ) as avg_issues_resolution_hours,
        avg(
            case
                when
                    project_key = 'POST'
                    and issue_type = 'Client Escalation'
                    and rr_department = 'Product'
                    and opsf_business_unit = 'Global Payroll (Non-US)'
                    then hours_to_resolution
            end
        ) as avg_escalations_resolution_hours
    from {{ ref('fact_jira_issues') }}
    where created_at >= '2023-06-01'
    group by 1
),

countries as (
    select
        d.month,
        count(distinct c.alpha_2) as countries_enabled
    from date_spine as d
        left join {{ ref('dim_gp_countries') }} as c
            on d.month >= c.gp_enabled_at
    group by 1
),

placeholder as (
    select
        month,
        'N/A' as csat_score,
        'N/A' as feature_adoption_rate,
        'N/A' as payroll_quality_score,
        'N/A' as cost_per_payslip
    from date_spine
),

final as (
    select
        d.month,

        -- Growth Metrics
        r.revenue_usd,
        w.closed_won,
        o.median_days_to_onboard,
        e.active_entities,
        e.active_contracts,
        co.countries_enabled,

        -- Experience Metrics
        c.churned_entities,
        p.csat_score,
        p.feature_adoption_rate,
        j.risks_tickets,
        j.issues_tickets,
        j.escalation_tickets,
        j.avg_risks_resolution_hours,
        j.avg_issues_resolution_hours,
        j.avg_escalations_resolution_hours,

        -- Cost & Efficiency Metrics
        p.cost_per_payslip,
        pr.days_to_process_payroll,
        cp.cycle_published_rate,
        p.payroll_quality_score,
        l1.l1_chatload,
        j.oshd_tickets

    from
        date_spine as d
        left join revenue as r
            on d.month = r.month
        left join closed_won as w
            on d.month = w.month
        left join onboarding as o
            on d.month = o.month
        left join active_entities_contracts as e
            on d.month = e.month
        left join churned as c
            on d.month = c.month
        left join time_to_run_payroll as pr
            on d.month = pr.month
        left join cycle_published as cp
            on d.month = cp.month
        left join l1_chatload as l1
            on d.month = l1.month
        left join jira_tickets as j
            on d.month = j.month
        left join countries as co
            on d.month = co.month
        left join placeholder as p
            on d.month = p.month
)

select *
from final
