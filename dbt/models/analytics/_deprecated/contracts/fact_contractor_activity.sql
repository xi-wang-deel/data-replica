-- fact_contractor_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily'],
    enabled = False
) }}


with active_contractor_contracts as (
    select
        aca.date as day,
        aca.contractor_profile_id as contractor_id,
        aca.organization_id,
        count(distinct aca.contract_id) as count_total_contracts_active,
        count(aca.contractor_profile_id) as count_unique_contracts_active,
        count(case when aca.contract_type_main = 'eor' then aca.contract_oid end) as count_eor_contracts_active,
        count(case when aca.contract_type_main = 'eor' and ec.exclusivity_end > current_date() then aca.contract_oid end)
            as count_exclusive_eor_contracts_active,
        count(case
            when
                aca.contract_type_main = 'eor'
                and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null) then aca.contract_oid
        end) as count_nonexclusive_eor_contracts_active,
        count(case when aca.contract_type_group = 'milestone' then aca.contract_oid end) as count_milestone_contracts_active,
        count(case when aca.contract_type_group = 'fixed' then aca.contract_oid end) as count_fixed_contracts_active,
        count(case when aca.contract_type_group = 'payg' then aca.contract_oid end) as count_payg_contracts_active,
        count(case when aca.is_shielded then aca.contract_oid end) as count_active_shielded_contracts,
        count(case when aca.contract_type_main = 'gp' then aca.contract_oid end) as count_gp_contracts_active,
        count(case when aca.contract_type_main = 'eor' and aca.is_effective then aca.contract_oid end) as count_eor_contracts_effective,
        count(case when aca.contract_type_main = 'eor' and ec.exclusivity_end > current_date() and aca.is_effective then aca.contract_oid end
        ) as count_exclusive_eor_contracts_effective,
        count(
            case
                when
                    aca.contract_type_main = 'eor'
                    and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null)
                    and aca.is_effective
                    then aca.contract_oid
            end
        ) as count_nonexclusive_eor_contracts_effective
    from
        {{ ref('int_contract_activity_daily') }} as aca
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on aca.contract_id = ec.contract_id
    where
        aca.contractor_profile_id is not null
        and aca.is_active = true
    group by 1, 2, 3
    order by 1, 2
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
    group by 1, 2, 3
    order by 1, 2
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
    group by 1, 2, 3
    order by 1, 2
),

active_contractor_advances as (
    select
        d.date,
        a.contractor_id,
        (
            select max(f.organization_id)
            from {{ ref('int_contracts') }} as f
            where f.worker_profile_id = a.contractor_id and f.created_at <= d.date
        )
            as organization_id,
        count(*) as count_total_advances_active,
        sum(a.advance_amount) as sum_total_advance_amount_active_usd,
        sum(a.discount_amount) as sum_total_advance_revenue_active_usd,
        sum(a.purchased_amount) as sum_total_advance_purchased_active_usd,
        sum(a.purchased_amount - a.repayment_amount) as sum_total_advance_outstanding_usd
    from
        {{ ref('dim_date') }} as d
        left join {{ ref('fact_advances') }} as a
            on
                d.date >= a.approved_at
                and a.approved_at is not null  -- approved so money is lent
                and (
                    (
                        a.status in ('active', 'overdue')  -- repaid or pending repayment, then can become 'paid' or 'lost'
                        and a.settled_at is null
                    )
                    or (
                        a.status = 'paid'
                        and d.date <= a.settled_at
                    )
                    or (
                        a.status = 'lost'
                        and d.date <= a.updated_at
                    )
                )
    where
        d.date <= current_date()
        and a.contractor_id is not null
    group by 1, 2, 3
    order by 1, 2
),

-- active_cards 
-- No expiry date for physical cards in the data right now, so no end date to work from
full_outer as (
    select
        -- Groupings, should only duplicate columns here
        coalesce(acc.day, cip.date) as day,
        coalesce(acc.contractor_id, cip.contractor_id) as contractor_id,
        coalesce(acc.organization_id, cip.organization_id) as organization_id,
        -- Contracts
        acc.count_total_contracts_active,
        acc.count_unique_contracts_active,
        acc.count_eor_contracts_active,
        acc.count_exclusive_eor_contracts_active,
        acc.count_nonexclusive_eor_contracts_active,
        acc.count_milestone_contracts_active,
        acc.count_fixed_contracts_active,
        acc.count_payg_contracts_active,
        acc.count_active_shielded_contracts,
        acc.count_gp_contracts_active,
        -- Contracts effective
        acc.count_eor_contracts_effective,
        acc.count_exclusive_eor_contracts_effective,
        acc.count_nonexclusive_eor_contracts_effective,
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
    from active_contractor_contracts as acc
        full outer join contractor_invoices_paid_at as cip
            on
                acc.day = cip.date
                and acc.contractor_id = cip.contractor_id
                and coalesce(acc.organization_id, 0) = coalesce(cip.organization_id, 0)
),

advance_eligibility as (
    select distinct
        contractor_id,
        validity_start_at::date as validity_start_date,
        validity_end_at::date as validity_end_date
    from {{ ref('stg_deel_public__advance_eligibility_intervals') }}
    where
        validity_start_at != validity_end_at
        or validity_end_at is null
)

select distinct
        -- Primary key
    {{ dbt_utils.generate_surrogate_key([
        'coalesce(sfo.day, aca.date)', 
        'coalesce(sfo.contractor_id, aca.contractor_id)', 
        'coalesce(sfo.organization_id, aca.organization_id)']) }}
        as key,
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
    advance_eligibility.contractor_id is not null as is_eligible_for_advance,
    coalesce(aca.count_total_advances_active, 0) as count_total_advances_active,
    coalesce(aca.sum_total_advance_amount_active_usd, 0) as sum_total_advance_amount_active_usd,
    coalesce(aca.sum_total_advance_revenue_active_usd, 0) as sum_total_advance_revenue_active_usd,
    coalesce(aca.sum_total_advance_purchased_active_usd, 0) as sum_total_advance_purchased_active_usd,
    coalesce(aca.sum_total_advance_outstanding_usd, 0) as sum_total_advance_outstanding_usd
from full_outer as sfo
    full outer join active_contractor_advances as aca
        on
            sfo.day = aca.date
            and sfo.contractor_id = aca.contractor_id
            and coalesce(sfo.organization_id, 0) = coalesce(aca.organization_id, 0)
    left join contractor_invoices_issued_at as cii
        on sfo.day = cii.date
        -- the ifnull is a quick fix to JOIN when client_id is NULL (e.g. global_payroll contracts where the client has not signed yet)
        and sfo.contractor_id = cii.contractor_id
        and sfo.organization_id = cii.organization_id
    left join advance_eligibility as advance_eligibility
        on
            coalesce(sfo.contractor_id, aca.contractor_id) = advance_eligibility.contractor_id
            and (
                (advance_eligibility.validity_end_date is null and coalesce(sfo.day, aca.date) >= advance_eligibility.validity_start_date)
                or (
                    advance_eligibility.validity_end_date is not null
                    and coalesce(sfo.day, aca.date) between advance_eligibility.validity_start_date and advance_eligibility.validity_end_date
                )
            )
