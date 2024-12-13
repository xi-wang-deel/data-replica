-- ic_actual_vs_expected_billing.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['mischarging_alerts', 'weekly']
) }}

-- import all sources
with contract_action_events as (select * from {{ ref('stg_deel_public__contract_action_events') }}),

work_statements as (select * from {{ ref('stg_deel_public__work_statements') }}),

pricing_changelogs as (select * from {{ ref('stg_deel_pricing__pricing_changelogs') }}),

pricing_applied as (select * from {{ ref('stg_deel_public__pricing_applied') }}),

pricing as (select * from {{ ref('stg_deel_public__pricing') }}),

pricing_ic_contract as (select * from {{ ref('stg_deel_public__pricing_ic_contract') }}),

service_reports as (select * from {{ ref('stg_deel_public__service_reports') }}),

int_contracts as (select * from {{ ref('int_contracts') }}),

dim_date as (select * from {{ ref('dim_date') }} where date_trunc('month', date) = date_trunc('month', dateadd('month', -1, current_date))),

base_team as (select * from {{ ref('base_team') }}),

revenues as (select * from {{ ref('fact_revenues_base') }}),

invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements'),
        ref('int_credit_notes'),
        ref('int_refund_statements')
    ]) }}
),

base_invoices as (
    select
        i.invoice_id,
        i.contract_id,
        i.recipient_legal_entity_id,
        i.team_id,
        i.type,
        i.status,
        atts.admin_invoice_cycle_type,
        atts.product_category,
        atts.is_management_fee,
        i.issued_at,
        i.due_date,
        i.payment_amount_usd
    from invoices as i
        left join {{ ref('int_invoice_attributes') }} as atts
            on i.invoice_id = atts.invoice_id
),

legal_entities as (select * from {{ ref('int_legal_entity') }}),


------- ACTUAL BILLING
actual_billing as (
--Gets revenue_in_usd for contracts which paid a fee in the month we check along with their first saas fee issue date.
    select
        revenues.organization_id,
        invoices.recipient_legal_entity_id,
        revenues.contract_id,
        min(invoices.issued_at::date) as first_saas_fee_issued_date,
        sum(coalesce(revenues.revenue_in_usd, 0)) as total_revenue_in_usd_previous_month
    from revenues as revenues
        left join base_invoices as invoices
            on revenues.invoice_id = invoices.invoice_id
    where
        date_trunc('month', revenues.revenue_date) = date_trunc('month', dateadd('month', -1, current_date))
        and revenues.new_revenue_stream in ('Contractor Monthly Fee', 'Contractor Monthly Variable Fee')
    group by all
),


------- EXPECTED BILLING

-- Part 1: Getting the most updated pricing info for teams and organizations

-- This part gets the changes of team and organization pricing to get the most updated price information.
pricing_change_log as (
    -- gets all team level pricing changes for IC
    select
        base_table.pricing_changelog_id,
        team.value['id']::string as team_id,
        null as organization_id,
        team.value['pricing']['pricingAppliedId']::int as pricing_applied_id,
        team.value['pricing']['fee']::float as fee,
        team.value['pricing']['salaryFee']::float as salary_fee,
        team.value['pricing']['feeType']::string as fee_type,
        team.value['pricing']['feeCalculationMethod']::string as fee_calculation_method,
        team.value['pricing']['name']::string as pricing_plan_name,
        'new' as pricing_type,
        base_table.updated_at as valid_from,
        lead(base_table.updated_at) over (partition by team.value['id']::string order by base_table.updated_at) as valid_to
    from pricing_changelogs as base_table,
        lateral flatten(input => base_table.new_pricing:teams) as team
    where
        base_table.product = 'CONTRACTOR'

    union all
    -- gets all org level pricing changes for IC
    select
        pricing_changelog_id,
        null as team_id,
        new_pricing['organization']['id']::number as organization_id,
        new_pricing['organization']['pricing']['pricingAppliedId']::int as pricing_applied_id,
        new_pricing['organization']['pricing']['fee']::float as fee,
        new_pricing['organization']['pricing']['salaryFee']::float as salary_fee,
        new_pricing['organization']['pricing']['feeType']::string as fee_type,
        new_pricing['organization']['pricing']['feeCalculationMethod']::string as fee_calculation_method,
        new_pricing['organization']['pricing']['name']::string as pricing_plan_name,
        'new' as pricing_type,
        updated_at as valid_from,
        lead(updated_at) over (partition by organization_id order by updated_at) as valid_to
    from pricing_changelogs
    where
        product = 'CONTRACTOR'
),

-- Create pricing history overview
pricing_history_base as (
    -- join valid to and from in pricing_validity_period to date spine, keep latest price change on any given day
    select
        coalesce(d.date, date_trunc('month', dateadd('month', -1, current_date))) as date,
        p.pricing_changelog_id,
        t.team_id,
        coalesce(p.organization_id, p.organization_id) as organization_id,
        case
            when p.organization_id is not null then 'org level'
            else 'team level'
        end as org_or_team_level,
        p.pricing_applied_id,
        p.fee,
        p.salary_fee,
        p.fee_type,
        p.fee_calculation_method,
        p.pricing_plan_name,
        p.valid_from,
        p.valid_to
    from dim_date as d
        inner join pricing_change_log as p
            on d.date >= date(p.valid_from) and (d.date <= date(p.valid_to) or p.valid_to is null)
        full outer join base_team as t
            on p.team_id = t.team_id
    -- get the latest valid pricing change log per each team/org. The base tables here either have team_id or org_id, not both at the same time.
    qualify rank() over (partition by coalesce(t.team_id, t.organization_id), date order by p.valid_from desc) = 1

),

-- Pricing information that was never changed should be taken from the static pricing tables
other_pricing_info as (
    select distinct
        t.organization_id,
        t.team_id,
        case
            when pa.organization_id is not null then 'org level'
            else 'team level'
        end as org_or_team_level,
        pricing_ic_contract.fee_calculation_method,
        p.pricing_plan_fee,
        p.salary_fee,
        p.fee_type,
        p.pricing_plan_name
    from base_team as t
        inner join pricing_applied as pa
            on t.team_id = pa.team_id or t.organization_id = pa.organization_id
        inner join pricing as p
            on pa.pricing_id = p.pricing_id
        left join pricing_ic_contract as pricing_ic_contract
            on pa.pricing_id = pricing_ic_contract.pricing_id
    where
        pa.product_type = 'CONTRACTOR'
),

-- Bring all the pricing information together, prioritize if there is an updated pricing, otherwise take the orginial pricing.
all_pricing_info as (
    select
        p.date,
        p.pricing_changelog_id,
        p.team_id,
        p.organization_id,
        coalesce(p.org_or_team_level, op.org_or_team_level, opo.org_or_team_level) as org_or_team_level,
        coalesce(p.fee, op.pricing_plan_fee, opo.pricing_plan_fee) as fee,
        coalesce(p.salary_fee, op.salary_fee, opo.salary_fee) as salary_fee,
        coalesce(p.fee_type, op.fee_type, opo.fee_type) as fee_type,
        coalesce(p.fee_calculation_method, op.fee_calculation_method, opo.fee_calculation_method, 'PAYABLE_CONTRACT') as fee_calculation_method,
        iff(coalesce(p.salary_fee, op.salary_fee, opo.salary_fee) != 0, 'percentage_priced', 'non_percentage_priced') as pricing_method
    from pricing_history_base as p
        left join other_pricing_info as op
            on p.team_id = op.team_id
        left join other_pricing_info as opo
            on p.organization_id = opo.organization_id

),

-- Part 2: Get the most updated team that the contract is in, in case contract changed teams.

-- Get all team changed for contracts moving to different teams
team_changelog as (
    select
        contract_action_event_id,
        contract_id,
        team_id_new,
        created_at as valid_from,
        lead(created_at) over (partition by contract_id order by created_at) as valid_to
    from contract_action_events
    where team_id_new is not null
),

-- Create team history overview
team_history as (
    -- join to date spine
    select
        d.date,
        p.contract_action_event_id,
        p.contract_id,
        p.team_id_new,
        p.valid_from,
        p.valid_to
    from dim_date as d
        inner join team_changelog as p
            on d.date >= date(p.valid_from) and (d.date <= date(p.valid_to) or p.valid_to is null)
    -- get the latest valid team change per contract.
    qualify rank() over (partition by p.contract_id, d.date order by p.valid_from desc) = 1
),


-- Part 3: Get expected payment issue dates for payable contracts

-- Check which contracts are payable
contract_payable_expected_issue_date as (
-- this cte gets every contract id and their associated 'work month' as described in this od page: https://wiki.deel.network/i/18610,
-- logic is to invoice expected issue date = payment cycle end + payment due days - invoice availability days - weekend(if pay before weekend is on)
    select distinct
    -- here we still need a distinct despite qualify as there are multiple invoices that has the same issue_at. We don't care which one we pick and
    -- don't want to make an explicit selection with qualify which would be misleading as we don't have a particular selection criteria.
        fi.contract_id,
        case
            when
                ws.is_pay_before_weekends = true and date_part('dw', date(fi.due_date)) = 6
                then dateadd(day, (-t.invoicereviewdays - 1), fi.due_date)
            when
                ws.is_pay_before_weekends = true and date_part('dw', date(fi.due_date)) = 0
                then dateadd(day, (-t.invoicereviewdays - 2), fi.due_date)
            else dateadd(day, (-t.invoicereviewdays), fi.due_date)
        end as expected_issue_date,
        case
            when
                fi.admin_invoice_cycle_type = 'cycle'
                then coalesce(date_trunc('month', expected_issue_date)::date, date_trunc('month', fi.issued_at)::date)
            when fi.admin_invoice_cycle_type = 'one_off' then date_trunc('month', fi.issued_at)::date
        end as work_month
    from base_invoices as fi
        left join work_statements as ws
            on fi.contract_id = ws.contract_id
        left join base_team as t
            on fi.team_id = t.team_id
    where
        fi.contract_id not like '-%'
        and fi.type = 'PAYMENT'
        and fi.status = 'paid'
        and fi.product_category = 'Unknown'
        and fi.is_management_fee = false
        and work_month = date_trunc('month', dateadd('month', -1, current_date))
    -- get the first invoice issued at of the month and latest work statement available (the most recent record)
    qualify rank() over (partition by fi.contract_id, work_month order by fi.issued_at asc) = 1

),

-- Part 4: Worker compensation

-- Check the compensation paid to the worker. Get the contact with their total compensation in month we're checking
worker_payments_previous_month as (
    select distinct
    -- distinct is needed here as we have the same pricing info for each date of the month and we only care about the dates that are matching to issued_at.
    -- we can't make a qualify here as we need as many rows as possible for each matching issued_at.
        c.contract_id,
        c.contract_oid,
        i.issued_at,
        i.payment_amount_usd
    from all_pricing_info as ph
        inner join int_contracts as c
            on ph.team_id = c.team_id
        inner join base_invoices as i
            on
                c.contract_id = i.contract_id
                and date_trunc('month', i.issued_at) = date_trunc('month', dateadd('month', -1, current_date))
        inner join service_reports as sr
            on
                c.contract_id = sr.contract_id
                and sr.type = 'saas_per_contract'
                and sr.period_id = to_char(date_trunc('month', dateadd('month', -1, current_date)), 'YYYY-MM')
        inner join base_invoices as saas_i
            on sr.invoice_id = saas_i.invoice_id
    where i.status = 'paid'
),

-- Calculate total compensation of the worker
worker_total_payments_previous_month as (
    select
        contract_id,
        sum(coalesce(payment_amount_usd, 0)) as compensation_previous_month
    from worker_payments_previous_month
    group by all
),


---- EXPECTED AND ACTUAL BILLING

-- This part brings all pricing info and other conditions together to get the expected pricing that should have been applied per legal entity
-- together with the billing that was actually applied.
base_expected_actual_billing as (
    select
        date_trunc('month', p.date) as month,
        coalesce(p.organization_id, l.organization_id) as organization_id,
        round(coalesce(th.team_id_new, p.team_id), 0)::string as team_id_at_time_of_check,
        p.org_or_team_level,
        p.fee,
        p.fee_type,
        c.company_name,
        c.contract_id,
        c.contract_oid,
        l.legal_entity_id,
        coalesce(iff(cp.contract_id is not null, 1, 0), 0) as was_payable_previous_month,
        comp.compensation_previous_month,
        sum(ab_legal_entity.total_revenue_in_usd_previous_month) as total_revenue_in_usd_previous_month,

        case
            -- get expected fee for non_percentage_priced teams
            when p.pricing_method = 'non_percentage_priced' and p.fee_type = 'FLAT' then 0
            when
                p.pricing_method = 'non_percentage_priced' and p.fee_calculation_method in ('PAYABLE_CONTRACT', 'ACTIVE_CONTRACT')
                then was_payable_previous_month * p.fee
            -- get expected fee for percentage_priced teams
            when p.pricing_method = 'percentage_priced' and p.fee_type = 'FLAT' then (p.salary_fee / 100) * comp.compensation_previous_month
            when
                p.pricing_method = 'percentage_priced' and p.fee_calculation_method in ('PAYABLE_CONTRACT', 'ACTIVE_CONTRACT')
                then ((p.salary_fee / 100) * coalesce(comp.compensation_previous_month, 0)) + (was_payable_previous_month * p.fee)
        end as expected_fee_in_usd_previous_month

    from all_pricing_info as p
        inner join int_contracts as c
            on p.team_id = c.team_id
        left join team_history as th
            on
                c.contract_id = th.contract_id
                and p.date = th.date
        left join actual_billing as ab_contract
            on c.contract_id = ab_contract.contract_id
        left join actual_billing as ab_legal_entity
            on
                c.client_legal_entity_id = ab_legal_entity.recipient_legal_entity_id
                and coalesce(ab_contract.first_saas_fee_issued_date, date_trunc('month', dateadd('month', -1, current_date))) = th.date --joins in the team that contract was in at the first saas fee issued invoice of the month we're checking
        left join worker_total_payments_previous_month as comp
            on c.contract_id = comp.contract_id
        left join contract_payable_expected_issue_date as cp
            on c.contract_id = cp.contract_id
        left join legal_entities as l
            on c.client_legal_entity_id = l.legal_entity_id
    where
        p.date
        = coalesce(date_trunc(month, ab_contract.first_saas_fee_issued_date), date_trunc('month', dateadd('month', -1, current_date)))
        and c.contract_type_main = 'ic' and not c.is_shielded
        and c.status != 'cancelled'
    group by all
),

-- Collect all expected and actual revenue in legal entity level
base_legal_entity_level as (
    select
        {{ dbt_utils.generate_surrogate_key(['legal_entity_id', 'organization_id']) }} as unique_key,
        month,
        organization_id,
        legal_entity_id,
        company_name,
        sum(expected_fee_in_usd_previous_month)
        + case
            when max(org_or_team_level) = 'org level' and max(fee_type) = 'FLAT' then 1 * max(fee)
            when max(org_or_team_level) = 'team level' and max(fee_type) = 'FLAT' then count(distinct team_id_at_time_of_check) * max(fee)
            else 0
        end
            as expected_revenue,
        coalesce(max(total_revenue_in_usd_previous_month), 0) as actual_revenue,
        (expected_revenue - actual_revenue) as revenue_difference_previous_month,
        iff(revenue_difference_previous_month > 10, true, false) as should_send_alert
    from base_expected_actual_billing
    where
        company_name not ilike '%deel %'
        and organization_id not in ('43511', '3536') -- remove deel orgs
    group by all
)

select *
from base_legal_entity_level
