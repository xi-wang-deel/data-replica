{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "aggregation",
    tags = ["aggregation", "transform"]
)}}

with active_contractor_contracts as (
    select 
        d.date,
        c.contractor_profile_id as contractor_id,
        count(*) as count_total_contracts_active,
        count(distinct c.client_profile_id) as count_unique_contracts_active,
        sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active,
        sum(case when contract_type = 'payg_milestones' then 1 else 0 end) as count_milestone_contracts_active,
        sum(case when contract_type = 'ongoing_time_based' then 1 else 0 end) as count_fixed_contracts_active,
        sum(case when contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 1 else 0 end) as count_payg_contracts_active
    from 
        {{ ref('dim_date') }} d
        left join {{ active_snapshot('contract_snapshot')}} c 
            on greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)  
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        left join {{ active_snapshot('profile_snapshot') }} p
            on c.contractor_profile_id = p.profile_id
    where 
        d.date <= current_date()
        and p.profile_type = 'contractor'
        and c.contract_id > 0
    group by 1,2
    order by 1,2
),

contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contractor_profile_id as contractor_id,
        count(*) as count_total_invoices_paid_at,
        sum(case 
                when contract_id > 0 and root_invoice_id is not null then 1 
                else 0 
            end) as count_contractor_invoices_paid_at,
        sum(case 
                when contract_id > 0 and root_invoice_id is not null then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
                else 0 
            end) as sum_contractor_invoices_paid_at_usd,
        sum(case 
                when contract_id > 0 and root_invoice_id is not null and currency <> payment_currency then 1 
                else 0 
            end) as count_contractor_fx_invoices_paid_at,
        sum(case 
                when contract_id > 0 and root_invoice_id is not null and currency <> payment_currency then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
                else 0 
            end) as sum_contractor_fx_invoices_paid_at_usd,
        sum(case 
                when contract_id < 0 and root_invoice_id is not null then 1 
                else 0 
            end) as count_deel_invoices_paid_at,
        sum(case 
                when contract_id < 0 and root_invoice_id is not null then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
                else 0 
            end) as sum_deel_invoices_paid_at_usd,
        sum(case 
                when contract_id < 0 and root_invoice_id is not null and currency <> payment_currency then 1 
                else 0 
            end) as count_deel_fx_invoices_paid_at,
        sum(case 
                when contract_id < 0 and root_invoice_id is not null and currency <> payment_currency then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
                else 0 
            end) as sum_deel_fx_invoices_paid_at_usd,
        sum(case 
                when root_invoice_id is null then 1 
                else 0 
            end) as count_mass_pay_invoices_paid_at,
        sum(case 
                when root_invoice_id is null then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
                else 0 
            end) as sum_mass_pay_invoices_paid_at_usd,
        sum(case 
                when root_invoice_id is null and currency <> payment_currency then 1 
                else 0 
            end) as count_mass_pay_fx_invoices_paid_at,
        sum(case 
                when root_invoice_id is null and currency <> payment_currency then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
                else 0 
            end) as sum_mass_pay_fx_invoices_paid_at_usd
    from {{ active_snapshot('invoices_snapshot') }}
    where 
        status = 'paid'
        and paid_at is not null
    group by 1,2
    order by 1,2
),

active_contractor_advances as (
    select 
        d.date,
        a.profile_id as contractor_id,
        count(*) as count_total_advances_active,
        sum(advance_amount) as sum_total_advance_amount_active_usd,
        sum(discount_amount) as sum_total_advance_revenue_active_usd
    from 
        {{ ref('dim_date') }} d
        left join {{ active_snapshot('advances_snapshot') }} a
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
    group by 1,2
    order by 1,2
),

contractor_advances_auto_approved as (
    select
        approved_at as date,
        profile_id as contractor_id,
        count(*) as count_total_advances_auto_approved,
        sum(advance_amount) as sum_total_advance_amount_auto_approved_usd
    from 
        {{ active_snapshot('advances_snapshot') }}
    where 
        approved_at is not null
        and pending_at is null
    group by 1,2
    order by 1,2
),

contractor_advances_manual_approved as (
    select
        approved_at as date,
        profile_id as contractor_id,
        count(*) as count_total_advances_manual_approved,
        sum(advance_amount) as sum_total_advance_amount_manual_approved_usd
    from 
        {{ active_snapshot('advances_snapshot') }}
    where 
        approved_at is not null
        and pending_at is not null
    group by 1,2
    order by 1,2
),

contractor_advances_declined as (
    select
        declined_at as date,
        profile_id as contractor_id,
        count(*) as count_total_advances_declined,
        sum(advance_amount) as sum_total_advance_amount_declined_usd
    from 
        {{ active_snapshot('advances_snapshot') }}
    where 
        declined_at is not null
    group by 1,2
    order by 1,2
),

contractor_advances_settled as (
    select
        settled_at as date,
        profile_id as contractor_id,
        count(*) as count_total_advances_settled,
        sum(advance_amount) as sum_total_advance_amount_settled_usd
    from 
        {{ active_snapshot('advances_snapshot') }}
    where 
        settled_at is not null
    group by 1,2
    order by 1,2
)

-- active_cards 
-- No expiry date for physical cards in the data right now, so no end date to work from

select
    -- Groupings, should only duplicate columns here
    coalesce(acc.date, cip.date, aca.date, caaa.date, cama.date, cad.date, cas.date) as day,
    coalesce(acc.contractor_id, cip.contractor_id, aca.contractor_id, caaa.contractor_id, cama.contractor_id, cad.contractor_id, cas.contractor_id) as contractor_id,
    case
        when day = last_day(day) then 1
        when day = current_date() then 1
        else 0
    end as is_month_last_day_or_now,
    -- Contracts
    coalesce(count_total_contracts_active, 0) as count_total_contracts_active,
    coalesce(count_unique_contracts_active, 0) as count_unique_contracts_active,
    coalesce(count_eor_contracts_active, 0) as count_eor_contracts_active,
    coalesce(count_milestone_contracts_active, 0) as count_milestone_contracts_active,
    coalesce(count_fixed_contracts_active, 0) as count_fixed_contracts_active,
    coalesce(count_payg_contracts_active, 0) as count_payg_contracts_active,
    -- Invoices
    coalesce(count_total_invoices_paid_at, 0) as count_total_invoices_paid_at,
    coalesce(count_contractor_invoices_paid_at, 0) as count_contractor_invoices_paid_at,
    coalesce(sum_contractor_invoices_paid_at_usd, 0) as sum_contractor_invoices_paid_at_usd,
    coalesce(count_contractor_fx_invoices_paid_at, 0) as count_contractor_fx_invoices_paid_at,
    coalesce(sum_contractor_fx_invoices_paid_at_usd, 0) as sum_contractor_fx_invoices_paid_at_usd,
    coalesce(count_deel_invoices_paid_at, 0) as count_deel_invoices_paid_at,
    coalesce(sum_deel_invoices_paid_at_usd, 0) as sum_deel_invoices_paid_at_usd,
    coalesce(count_deel_fx_invoices_paid_at, 0) as count_deel_fx_invoices_paid_at,
    coalesce(sum_deel_fx_invoices_paid_at_usd, 0) as sum_deel_fx_invoices_paid_at_usd,
    coalesce(count_mass_pay_invoices_paid_at, 0) as count_mass_pay_invoices_paid_at,
    coalesce(sum_mass_pay_invoices_paid_at_usd, 0) as sum_mass_pay_invoices_paid_at_usd,
    coalesce(count_mass_pay_fx_invoices_paid_at, 0) as count_mass_pay_fx_invoices_paid_at,
    coalesce(sum_mass_pay_fx_invoices_paid_at_usd, 0) as sum_mass_pay_fx_invoices_paid_at_usd,
    -- Advances
    coalesce(count_total_advances_active, 0) as count_total_advances_active,
    coalesce(sum_total_advance_amount_active_usd, 0) as sum_total_advance_amount_active_usd,
    coalesce(sum_total_advance_revenue_active_usd, 0) as sum_total_advance_revenue_active_usd,
    coalesce(count_total_advances_auto_approved, 0) as count_total_advances_auto_approved,
    coalesce(sum_total_advance_amount_auto_approved_usd, 0) as sum_total_advance_amount_auto_approved_usd,
    coalesce(count_total_advances_manual_approved, 0) as count_total_advances_manual_approved,
    coalesce(sum_total_advance_amount_manual_approved_usd, 0) as sum_total_advance_amount_manual_approved_usd,
    coalesce(count_total_advances_auto_approved + count_total_advances_manual_approved, 0) as count_total_advances_approved,
    coalesce(sum_total_advance_amount_auto_approved_usd + sum_total_advance_amount_manual_approved_usd, 0) as sum_total_advance_amount_approved_usd,
    coalesce(count_total_advances_declined, 0) as count_total_advances_declined,
    coalesce(sum_total_advance_amount_declined_usd, 0) as sum_total_advance_amount_declined_usd,
    coalesce(count_total_advances_settled, 0) as count_total_advances_settled,
    coalesce(sum_total_advance_amount_settled_usd, 0) as sum_total_advance_amount_settled_usd

from 
    active_contractor_contracts acc
    full outer join contractor_invoices_paid_at cip
        on acc.date = cip.date
        and acc.contractor_id = cip.contractor_id
    full outer join active_contractor_advances aca
        on acc.date = aca.date
        and acc.contractor_id = aca.contractor_id
    full outer join contractor_advances_auto_approved caaa
        on acc.date = caaa.date
        and acc.contractor_id = caaa.contractor_id
    full outer join contractor_advances_manual_approved cama
        on acc.date = cama.date
        and acc.contractor_id = cama.contractor_id
    full outer join contractor_advances_declined cad
        on acc.date = cad.date
        and acc.contractor_id = cad.contractor_id
    full outer join contractor_advances_settled cas
        on acc.date = cas.date
        and acc.contractor_id = cas.contractor_id

order by 1 desc, 2
