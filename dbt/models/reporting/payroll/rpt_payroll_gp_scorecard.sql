-- rpt_payroll_gp_scorecard.sql


{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['bi_daily']
) }}

with revenue as (
    select
        to_char(r.revenue_date, 'YYYY-MM') as month,
        sum(r.revenue_in_usd) as revenue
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
        to_char(closed_won_date, 'YYYY-MM') as month,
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
        to_char(first_payroll_cycle_generated_at, 'YYYY-MM') as month,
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
        to_char(activity_date, 'YYYY-MM') as month,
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
        to_char(a.activity_date, 'YYYY-MM') as month,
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
        to_char(cycle_start_date, 'YYYY-MM') as month,
        avg(datediff(day, first_payroll_submitted_at, first_payroll_approved_at)) as days_to_process_payroll
    from {{ ref('fact_deel_employment_payroll_cycles') }}
    where
        cycle_start_date between '2023-06-01' and current_date()
        and experience_type = 'GP'
    group by 1
),

cycle_published as (
    select
        to_char(cycle_start_date, 'YYYY-MM') as month,
        count(distinct payroll_event_id) as pay_cycles,
        count(distinct case when payslip_publishing_status in ('on-time', 'early') then payroll_event_id end) as published_ontime_cycles,
        count(distinct case when first_payslip_published_at is not null then payroll_event_id end) as published_cycles,
        count(distinct case when payslip_publishing_status in ('on-time', 'early') then payroll_event_id end)
        / count(distinct payroll_event_id) as published_ontime_rate,
        count(distinct case when first_payslip_published_at is not null then payroll_event_id end)
        / count(distinct payroll_event_id) as cycle_published_rate
    from {{ ref('fact_deel_employment_payroll_cycles') }}
    where
        cycle_start_date between '2023-06-01' and current_date()
        and experience_type = 'GP'
    group by 1
),

l1_chatload as (
    select
        to_char(t.created_at, 'YYYY-MM') as month,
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
        to_char(created_at, 'YYYY-MM') as month,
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

date_spine as (
    select distinct to_date(to_char(date, 'YYYY-MM-01')) as month
    from {{ ref('dim_date') }}
    where date between to_date('2023-06-01') and current_date()
),

countries as (
    select
        to_char(d.month, 'YYYY-MM') as month,
        count(distinct c.alpha_2) as countries_enabled
    from date_spine as d
        left join {{ ref('dim_gp_countries') }} as c
            on d.month >= c.gp_enabled_at
    group by 1
),

placeholder as (
    select
        to_char(month, 'YYYY-MM') as month,
        'N/A' as csat_score,
        'N/A' as feature_adoption_rate,
        'N/A' as payroll_quality_score,
        'N/A' as cost_per_payslip
    from date_spine
),

final as (
    select
        w.*,
        r.revenue,
        o.median_days_to_onboard,
        e.active_entities,
        e.active_contracts,
        c.churned_entities,
        pr.days_to_process_payroll,
        cp.cycle_published_rate,
        co.countries_enabled,
        l1.l1_chatload,
        j.oshd_tickets,
        j.risks_tickets,
        j.issues_tickets,
        j.escalation_tickets,
        j.avg_risks_resolution_hours,
        j.avg_issues_resolution_hours,
        j.avg_escalations_resolution_hours,
        p.csat_score,
        p.feature_adoption_rate,
        p.payroll_quality_score,
        p.cost_per_payslip

    from closed_won as w
        left join revenue as r
            on w.month = r.month
        left join onboarding as o
            on w.month = o.month
        left join active_entities_contracts as e
            on w.month = e.month
        left join churned as c
            on w.month = c.month
        left join time_to_run_payroll as pr
            on w.month = pr.month
        left join cycle_published as cp
            on w.month = cp.month
        left join l1_chatload as l1
            on w.month = l1.month
        left join jira_tickets as j
            on w.month = j.month
        left join countries as co
            on w.month = co.month
        left join placeholder as p
            on w.month = p.month
)

select *
from final
