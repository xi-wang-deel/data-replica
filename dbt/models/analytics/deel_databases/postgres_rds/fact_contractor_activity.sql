-- fact_contractor_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly']
) }}

-- TODO: Use fact_contract_history as the base for these queries

with active_contractor_contracts as (
    select 
        d.date,
        c.contractor_profile_id as contractor_id,
        c.organization_id,
        sum(case when c.contract_type != 'employee' then 1 else 0 end) as count_total_contracts_active, -- eor and employee are duplicated
        count(distinct c.client_profile_id) as count_unique_contracts_active,
        sum(case when c.contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active,
        sum(case when c.contract_type = 'eor' and ec.exclusivity_end > current_date() then 1 else 0 end) as count_exclusive_eor_contracts_active,
        sum(case when c.contract_type = 'eor'
            and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null)
            then 1 else 0 end) as count_nonexclusive_eor_contracts_active,
        sum(case when c.contract_type = 'payg_milestones' then 1 else 0 end) as count_milestone_contracts_active,
        sum(case when c.contract_type = 'ongoing_time_based' then 1 else 0 end) as count_fixed_contracts_active,
        sum(case when c.contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 1 else 0 end) as count_payg_contracts_active,
        sum(case when c.is_shielded = true then 1 else 0 end) as count_active_shielded_contracts,
        sum(case when c.contract_type in ('shield_msa', 'global_payroll', 'hris_direct_employee') then 1 else 0 end) as count_gp_contracts_active
    from 
        {{ ref('dim_date') }} d
        left join {{ ref('fact_contracts') }} c
            on greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        left join {{ active_snapshot('eor_contract_snapshot') }} ec 
            on c.contract_id = ec.contract_id
    where 
        d.date <= current_date()
        and c.contractor_profile_id is not null
    group by 1,2,3
    order by 1,2
),

active_contractor_contracts_effective as (
    select 
        d.date,
        c.contractor_profile_id as contractor_id,
        c.organization_id,
        sum(case when c.contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_effective,
        sum(case when c.contract_type = 'eor' and ec.exclusivity_end > current_date() then 1 else 0 end) as count_exclusive_eor_contracts_effective,
        sum(case when c.contract_type = 'eor'
            and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null)
            then 1 else 0 end) as count_nonexclusive_eor_contracts_effective
    from 
        {{ ref('dim_date') }} d
        left join {{ ref('fact_contracts') }} c 
            on c.effective_date <= d.date  -- effective from
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        left join {{ active_snapshot('eor_contract_snapshot') }} ec 
            on c.contract_id = ec.contract_id
    where 
        d.date <= current_date() + interval '3 month'
        and c.contractor_profile_id is not null
    group by 1,2,3
    order by 1,2
),

contractor_invoices_issued_at as (
    select
        date_trunc('day', issued_at) as date,
        contractor_profile_id as contractor_id,
        organization_id,
        count(*) as count_total_invoices_issued_at,
        sum(case when status in ('processing', 'paid') then 1 else 0 end) as count_total_invoices_issued_at_paid_processing,
        sum(case when status in ('processing', 'paid') then amount_usd else 0 end) as sum_total_invoices_issued_at_usd_paid_processing
    from {{ ref('base_invoices') }}
    where type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1,2,3
    order by 1,2
),

contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contractor_profile_id as contractor_id,
        organization_id,
        count(*) as count_total_invoices_paid_at,
        sum(case 
                when contract_id > 0 and is_parent_invoice = false then 1 
                else 0 
            end) as count_contractor_invoices_paid_at,
        sum(case 
                when contract_id > 0 and is_parent_invoice = false then amount_usd
                else 0 
            end) as sum_contractor_invoices_paid_at_usd,
        sum(case 
                when contract_id > 0 and is_parent_invoice = false and currency != payment_currency then 1 
                else 0 
            end) as count_contractor_fx_invoices_paid_at,
        sum(case 
                when contract_id > 0 and is_parent_invoice = false and currency != payment_currency then amount_usd
                else 0 
            end) as sum_contractor_fx_invoices_paid_at_usd,
        sum(case 
                when contract_id < 0 and is_parent_invoice = false then 1 
                else 0 
            end) as count_deel_invoices_paid_at,
        sum(case 
                when contract_id < 0 and is_parent_invoice = false then amount_usd
                else 0 
            end) as sum_deel_invoices_paid_at_usd,
        sum(case 
                when contract_id < 0 and is_parent_invoice = false and currency != payment_currency then 1 
                else 0 
            end) as count_deel_fx_invoices_paid_at,
        sum(case 
                when contract_id < 0 and is_parent_invoice = false and currency != payment_currency then amount_usd
                else 0 
            end) as sum_deel_fx_invoices_paid_at_usd,
        sum(case 
                when is_parent_invoice = true then 1 
                else 0 
            end) as count_mass_pay_invoices_paid_at,
        sum(case 
                when is_parent_invoice = true then amount_usd
                else 0 
            end) as sum_mass_pay_invoices_paid_at_usd,
        sum(case 
                when is_parent_invoice = true and currency != payment_currency then 1 
                else 0 
            end) as count_mass_pay_fx_invoices_paid_at,
        sum(case 
                when is_parent_invoice = true and currency != payment_currency then amount_usd
                else 0 
            end) as sum_mass_pay_fx_invoices_paid_at_usd
    from {{ ref('base_invoices') }}
    where 
        is_paid = true
        and contractor_profile_id is not null
        and type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1,2,3
    order by 1,2
),

active_contractor_advances as (
    select 
        d.date,
        a.contractor_id,
        (select max(organization_id) from {{ ref('fact_contracts') }} where contractor_profile_id = a.contractor_id and created_at <= d.date) as organization_id,
        count(*) as count_total_advances_active,
        sum(a.advance_amount) as sum_total_advance_amount_active_usd,
        sum(a.discount_amount) as sum_total_advance_revenue_active_usd,
        sum(a.purchased_amount) as sum_total_advance_purchased_active_usd,
        sum(a.purchased_amount - a.repayment_amount) as sum_total_advance_outstanding_usd
    from 
        {{ ref('dim_date') }} d
        left join {{ ref('fact_advances') }} a
            on a.approved_at <= d.date
            and a.approved_at is not null  -- approved so money is lent
            and (
                (a.status in ('active', 'overdue')  -- repaid or pending repayment, then can become 'paid' or 'lost'
                    and a.settled_at is null)
                or (a.status = 'paid'
                    and a.settled_at >= d.date)
                or (a.status = 'lost'
                    and a.updated_at >= d.date)
            )
    where 
        d.date <= current_date()
        and a.contractor_id is not null
    group by 1,2,3
    order by 1,2
),

-- active_cards 
-- No expiry date for physical cards in the data right now, so no end date to work from
first_full_outer as (
    select
        -- Groupings, should only duplicate columns here
        coalesce(acc.date, acce.date) as day,
        coalesce(acc.contractor_id, acce.contractor_id) as contractor_id,
        coalesce(acc.organization_id, acce.organization_id) as organization_id,

        -- Contracts
        coalesce(acc.count_total_contracts_active, 0) as count_total_contracts_active,
        coalesce(acc.count_unique_contracts_active, 0) as count_unique_contracts_active,
        coalesce(acc.count_eor_contracts_active, 0) as count_eor_contracts_active,
        coalesce(acc.count_exclusive_eor_contracts_active, 0) as count_exclusive_eor_contracts_active,
        coalesce(acc.count_nonexclusive_eor_contracts_active, 0) as count_nonexclusive_eor_contracts_active,
        coalesce(acc.count_milestone_contracts_active, 0) as count_milestone_contracts_active,
        coalesce(acc.count_fixed_contracts_active, 0) as count_fixed_contracts_active,
        coalesce(acc.count_payg_contracts_active, 0) as count_payg_contracts_active,
        coalesce(acc.count_active_shielded_contracts, 0) as count_active_shielded_contracts,
        coalesce(acc.count_gp_contracts_active, 0) as count_gp_contracts_active,
        -- Contracts effective
        coalesce(acce.count_eor_contracts_effective, 0) as count_eor_contracts_effective,
        coalesce(acce.count_exclusive_eor_contracts_effective, 0) as count_exclusive_eor_contracts_effective,
        coalesce(acce.count_nonexclusive_eor_contracts_effective, 0) as count_nonexclusive_eor_contracts_effective
    from
        active_contractor_contracts acc
        full outer join active_contractor_contracts_effective acce
            on acc.date = acce.date
            and acc.contractor_id = acce.contractor_id
            and ifnull(acc.organization_id, 0) = ifnull(acce.organization_id, 0)
    order by 1 desc, 2
),

second_full_outer as (
    select
        -- Groupings, should only duplicate columns here
        coalesce(ffo.day, cip.date) as day,
        coalesce(ffo.contractor_id, cip.contractor_id) as contractor_id,
        coalesce(ffo.organization_id, cip.organization_id) as organization_id,
        -- Contracts
        ffo.count_total_contracts_active,
        ffo.count_unique_contracts_active,
        ffo.count_eor_contracts_active,
        ffo.count_exclusive_eor_contracts_active,
        ffo.count_nonexclusive_eor_contracts_active,
        ffo.count_milestone_contracts_active,
        ffo.count_fixed_contracts_active,
        ffo.count_payg_contracts_active,
        ffo.count_active_shielded_contracts,
        ffo.count_gp_contracts_active,
        -- Contracts effective
        ffo.count_eor_contracts_effective,
        ffo.count_exclusive_eor_contracts_effective,
        ffo.count_nonexclusive_eor_contracts_effective,
        -- Invoices
        coalesce(cip.count_total_invoices_paid_at, 0) as count_total_invoices_paid_at,
        coalesce(cip.count_contractor_invoices_paid_at, 0) as count_contractor_invoices_paid_at,
        coalesce(cip.sum_contractor_invoices_paid_at_usd, 0) as sum_contractor_invoices_paid_at_usd,
        coalesce(cip.count_contractor_fx_invoices_paid_at, 0) as count_contractor_fx_invoices_paid_at,
        coalesce(cip.sum_contractor_fx_invoices_paid_at_usd, 0) as sum_contractor_fx_invoices_paid_at_usd,
        coalesce(cip.count_deel_invoices_paid_at, 0) as count_deel_invoices_paid_at,
        coalesce(cip.sum_deel_invoices_paid_at_usd, 0) as sum_deel_invoices_paid_at_usd,
        coalesce(cip.count_deel_fx_invoices_paid_at, 0) as count_deel_fx_invoices_paid_at,
        coalesce(cip.sum_deel_fx_invoices_paid_at_usd, 0) as sum_deel_fx_invoices_paid_at_usd,
        coalesce(cip.count_mass_pay_invoices_paid_at, 0) as count_mass_pay_invoices_paid_at,
        coalesce(cip.sum_mass_pay_invoices_paid_at_usd, 0) as sum_mass_pay_invoices_paid_at_usd,
        coalesce(cip.count_mass_pay_fx_invoices_paid_at, 0) as count_mass_pay_fx_invoices_paid_at,
        coalesce(cip.sum_mass_pay_fx_invoices_paid_at_usd, 0) as sum_mass_pay_fx_invoices_paid_at_usd
    from first_full_outer ffo
        full outer join contractor_invoices_paid_at cip
            on ffo.day = cip.date
            and ffo.contractor_id = cip.contractor_id
            and ifnull(ffo.organization_id, 0) = ifnull(cip.organization_id, 0)
)

select
    -- Primary key
    {{ dbt_utils.surrogate_key(['coalesce(sfo.day, aca.date)', 'coalesce(sfo.contractor_id, aca.contractor_id)', 'coalesce(sfo.organization_id, aca.organization_id)']) }} as key,
    -- Groupings, should only duplicate columns here
    coalesce(sfo.day, aca.date) as day,
    coalesce(sfo.contractor_id, aca.contractor_id) as contractor_id,
    coalesce(sfo.organization_id, aca.organization_id) as organization_id,
    case
        when day = last_day(day) and date_trunc('month', day) != date_trunc('month', current_date()) then 1
        when day = current_date() then 1
        else 0
    end as is_month_last_day_or_now,
    case
        when day = last_day(day, 'quarter') and date_trunc('quarter', day) != date_trunc('quarter', current_date()) then 1
        when day = current_date() then 1
        else 0
    end as is_end_of_quarter_or_now,
    -- Contracts
    sfo.count_total_contracts_active,
    sfo.count_unique_contracts_active,
    sfo.count_eor_contracts_active,
    sfo.count_exclusive_eor_contracts_active,
    sfo.count_nonexclusive_eor_contracts_active,
    sfo.count_milestone_contracts_active,
    sfo.count_fixed_contracts_active,
    sfo.count_payg_contracts_active,
    sfo.count_active_shielded_contracts,
    sfo.count_gp_contracts_active,
    -- Contracts effective
    sfo.count_eor_contracts_effective,
    sfo.count_exclusive_eor_contracts_effective,
    sfo.count_nonexclusive_eor_contracts_effective,
    -- Invoices
    sfo.count_total_invoices_paid_at,
    sfo.count_contractor_invoices_paid_at,
    sfo.sum_contractor_invoices_paid_at_usd,
    sfo.count_contractor_fx_invoices_paid_at,
    sfo.sum_contractor_fx_invoices_paid_at_usd,
    sfo.count_deel_invoices_paid_at,
    sfo.sum_deel_invoices_paid_at_usd,
    sfo.count_deel_fx_invoices_paid_at,
    sfo.sum_deel_fx_invoices_paid_at_usd,
    sfo.count_mass_pay_invoices_paid_at,
    sfo.sum_mass_pay_invoices_paid_at_usd,
    sfo.count_mass_pay_fx_invoices_paid_at,
    sfo.sum_mass_pay_fx_invoices_paid_at_usd,
    -- Issued Invoices
    coalesce(cii.count_total_invoices_issued_at, 0) as count_total_invoices_issued_at,
    coalesce(cii.count_total_invoices_issued_at_paid_processing, 0) as count_total_invoices_issued_at_paid_processing,
    coalesce(cii.sum_total_invoices_issued_at_usd_paid_processing, 0) as sum_total_invoices_issued_at_usd_paid_processing,
    -- Advances
    coalesce(aca.count_total_advances_active, 0) as count_total_advances_active,
    coalesce(aca.sum_total_advance_amount_active_usd, 0) as sum_total_advance_amount_active_usd,
    coalesce(aca.sum_total_advance_revenue_active_usd, 0) as sum_total_advance_revenue_active_usd,
    coalesce(aca.sum_total_advance_purchased_active_usd, 0) as sum_total_advance_purchased_active_usd,
    coalesce(aca.sum_total_advance_outstanding_usd, 0) as sum_total_advance_outstanding_usd
from second_full_outer sfo
    full outer join active_contractor_advances aca
        on sfo.day = aca.date
        and sfo.contractor_id = aca.contractor_id
        and ifnull(sfo.organization_id, 0) = ifnull(aca.organization_id, 0)
    left join contractor_invoices_issued_at cii
        on sfo.day = cii.date
        -- the ifnull is a quick fix to JOIN when client_id is NULL (e.g. global_payroll contracts where the client has not signed yet)
        and sfo.contractor_id = cii.contractor_id
        and sfo.organization_id = cii.organization_id
