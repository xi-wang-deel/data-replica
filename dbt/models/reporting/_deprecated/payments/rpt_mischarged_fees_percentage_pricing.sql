-- rpt_mischarged_fees_percentage_pricing.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['mischarging_alerts'],
    enabled = false
) }}


-- Get all teams with percentage pricing
with teams_with_percentange_pricing as (
    select distinct
        t.organization_id,
        t.team_id,
        case
            when pa.organization_id is not null then 'org level'
            else 'team level'
        end as org_or_team_level,
        pricing_ic_contract.fee_calculation_method,
        pa.created_at,
        pa.updated_at,
        pa.trial_expires_at,
        p.pricing_plan_fee,
        p.salary_fee,
        p.fee_type,
        p.pricing_plan_name
    from {{ ref('dim_team') }} as t
        inner join {{ ref('stg_deel_public__pricing_applied') }} as pa
            on (t.team_id = pa.team_id or t.organization_id = pa.organization_id)
        inner join {{ ref('stg_deel_public__pricing') }} as p
            on pa.pricing_id = p.pricing_id
        left join {{ ref('stg_deel_public__pricing_ic_contract') }} as pricing_ic_contract
            on pa.pricing_id = pricing_ic_contract.pricing_id
        inner join {{ ref('dim_organization') }} as o
            on t.organization_id = o.organization_id
    where
        pa.product_type = 'CONTRACTOR'
        and (pa.trial_expires_at is null or pa.trial_expires_at < current_date())
        and pa.pricing_expired_at is null
        and p.pricing_plan_name != 'Standard' --Custom, YC, Low Cost Country, Startups etc
        and p.salary_fee != 0
        and (not o.is_churn or o.is_churn is null)
        and o.organization_id != '3536' -- Deel
),

-- Get revenue per legal entity that percentage priced teams are in
previous_month_revenues_per_legal_entity as (
    select
        e.legal_entity_id,
        sum(coalesce(r.revenue_in_usd, 0)) as total_revenue_in_usd_previous_month
    from teams_with_percentange_pricing as t
        inner join {{ ref('fact_revenues') }} as r
            on t.team_id = r.team_id
        left join {{ ref('dim_legal_entity') }} as e
            on r.organization_id = e.organization_id
    where
        r.revenue_stream_id in ('28', '29')
        and date_trunc(month, r.revenue_date) = date_trunc('month', dateadd('month', -1, current_date))
    group by 1
),

-- Get compensation of each contract belonging to percentage priced teams
compensation_previous_month as (
    select
        c.contract_id,
        sum(coalesce(i.payment_amount_usd, 0)) as compensation_previous_month
    from teams_with_percentange_pricing as t
        inner join {{ ref('int_contracts') }} as c
            on t.team_id = c.team_id
        inner join {{ ref('base_invoices') }} as i
            on
                c.contract_id = i.contract_id
                and i.issued_at between date_trunc('month', dateadd('month', -1, current_date)) and last_day(dateadd('month', -1, current_date))
        inner join {{ ref('stg_deel_public__service_reports') }} as sr
            on
                c.contract_id = sr.contract_id
                and sr.type = 'saas_per_contract'
                and sr.period_id = to_char(date_trunc('month', dateadd('month', -1, current_date)), 'YYYY-MM')
        inner join {{ ref('base_invoices') }} as saas_i
            on sr.invoice_id = saas_i.invoice_id
    where i.status = 'paid'
    group by 1

),

-- Get contract payables status, expected revenue for percentage priced teams
base as (
    select distinct
        t.organization_id,
        t.team_id,
        t.org_or_team_level,
        t.created_at,
        t.updated_at,
        t.trial_expires_at,
        t.pricing_plan_fee,
        t.salary_fee,
        t.fee_type,
        t.pricing_plan_name,
        c.contract_id,
        c.contract_oid,
        c.client_legal_entity_id as legal_entity_id,
        c.client_legal_company_name as legal_company_name,
        coalesce(cp.contract_id is not null, false) as was_payable_previous_month,
        r.total_revenue_in_usd_previous_month,
        comp.compensation_previous_month,
        case
            when t.fee_type = 'FLAT' then (t.salary_fee / 100) * comp.compensation_previous_month
            when t.fee_calculation_method = 'ACTIVE_CONTRACT' then ((t.salary_fee / 100) * comp.compensation_previous_month) + t.pricing_plan_fee
            when
                t.fee_calculation_method = 'PAYABLE_CONTRACT' or t.fee_calculation_method is null
                then
                    ((t.salary_fee / 100) * coalesce(comp.compensation_previous_month, 0)) + (was_payable_previous_month::number * t.pricing_plan_fee)
        end as expected_revenue_previous_month
    from teams_with_percentange_pricing as t
        inner join {{ ref('int_contracts') }} as c
            on t.team_id = c.team_id
        inner join {{ ref('int_contract_activity_daily') }} as ca
            on
                c.contract_id = ca.contract_id
                and ca.date between date_trunc('month', dateadd('month', -1, current_date)) and last_day(dateadd('month', -1, current_date))
        left join {{ ref('int_contract_payable_monthly') }} as cp
            on
                c.contract_id = cp.contract_id
                and cp.reporting_month between date_trunc('month', dateadd('month', -1, current_date)) and last_day(
                    dateadd('month', -1, current_date)
                )
        left join previous_month_revenues_per_legal_entity as r
            on c.client_legal_entity_id = r.legal_entity_id
        left join compensation_previous_month as comp
            on c.contract_id = comp.contract_id
    where
        c.contract_type_main = 'ic'
        and r.legal_entity_id != '56965' -- Deel Inc

),

-- This cte is handling edge cases where there is different pricing rules for teams
exceptionally_priced_team_expected_revenue as (
    select
        legal_entity_id,
        iff(count(was_payable_previous_month::number) > 0, true, false) as has_payable_worker_previous_month,
        case
            when org_or_team_level = 'team level' and has_payable_worker_previous_month then count(distinct team_id) * pricing_plan_fee
            when org_or_team_level = 'org level' and has_payable_worker_previous_month then pricing_plan_fee
        end as expected_revenue_per_legal_entity_previous_month
    from base
    where fee_type = 'FLAT'
    group by legal_entity_id, org_or_team_level, pricing_plan_fee, fee_type --noqa
),

-- Expected revenue per legal entity of each percentage priced teams
expected_legal_entity_level_revenue as (
    select
        b.legal_entity_id,
        b.organization_id,
        b.total_revenue_in_usd_previous_month,
        case
            when
                ep.legal_entity_id is not null
                then sum(coalesce(b.expected_revenue_previous_month, 0)) + ep.expected_revenue_per_legal_entity_previous_month
            when ep.legal_entity_id is null then sum(coalesce(b.expected_revenue_previous_month, 0))
        end as total_expected_revenue_in_usd_previous_month,
        b.total_revenue_in_usd_previous_month - total_expected_revenue_in_usd_previous_month as revenue_difference_previous_month,
        iff(revenue_difference_previous_month < -10, true, false) as should_send_alert
    from base as b
        left join exceptionally_priced_team_expected_revenue as ep
            on b.legal_entity_id = ep.legal_entity_id
    group by --noqa
        b.legal_entity_id,
        b.organization_id,
        b.total_revenue_in_usd_previous_month,
        ep.legal_entity_id,
        ep.expected_revenue_per_legal_entity_previous_month
)



select *
from expected_legal_entity_level_revenue
