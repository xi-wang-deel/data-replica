{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

with active_client_contracts as (
    select 
        d.date,
        c.client_profile_id as client_id,
        sum(case when c.contract_type != 'employee' then 1 else 0 end) as count_total_contracts_active,  -- eor and employee are duplicated
        count(distinct c.contractor_profile_id) as count_unique_contracts_active,
        sum(case when c.contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active,
        sum(case when c.contract_type = 'eor' and ec.exclusivity_end > current_date() then 1 else 0 end) as count_exclusive_eor_contracts_active,
        sum(case when c.contract_type = 'eor' 
            and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null)
            then 1 else 0 end) as count_nonexclusive_eor_contracts_active,
        sum(case when c.contract_type = 'payg_milestones' then 1 else 0 end) as count_milestone_contracts_active,
        sum(case when c.contract_type = 'ongoing_time_based' then 1 else 0 end) as count_fixed_contracts_active,
        sum(case when c.contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 1 else 0 end) as count_payg_contracts_active,
        sum(case when c.contract_type = 'shield_msa' then 1 else 0 end) as count_shield_msas_active
    from 
        {{ ref('dim_date') }} d
        left join {{ active_snapshot('contract_snapshot') }} c
            on
             case
                when c.CONTRACT_TYPE != 'shield_msa' then
                    greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
                    and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
                    and c.contract_id > 0
                    and (
                        (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                            and c.completed_at is null)
                        or (c.status in ('completed', 'cancelled', 'user_cancelled')
                            and c.completed_at >= d.date)
                        )
                else
                    c.CREATED_AT <= d.date
                    and (c.CREATED_AT is not null)  -- contract started
                    and c.contract_id > 0
                    and (
                        (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                            and c.completed_at is null)
                        or (c.status in ('completed', 'cancelled', 'user_cancelled')
                            and c.completed_at >= d.date)
                        )
             end
        left join {{ active_snapshot('eor_contract_snapshot') }} ec 
            on c.contract_id = ec.contract_id
    where 
        d.date <= current_date()
    group by 1,2
    order by 1,2
),

active_client_contracts_effective as (
    select 
        d.date,
        c.client_profile_id as client_id,
        sum(case when c.contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_effective,
        sum(case when c.contract_type = 'eor' and ec.exclusivity_end > current_date() then 1 else 0 end) as count_exclusive_eor_contracts_effective,
        sum(case when c.contract_type = 'eor' 
            and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null)
            then 1 else 0 end) as count_nonexclusive_eor_contracts_effective
    from 
        {{ ref('dim_date') }} d
        left join {{ active_snapshot('contract_snapshot') }} c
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
    -- no date filter, want everything in future also
    where 
        d.date <= current_date() + interval '3 month'
    group by 1,2
    order by 1,2
),

client_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        profile_id as client_id,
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
                when contract_id > 0 and root_invoice_id is not null and currency != payment_currency then 1
                else 0 
            end) as count_contractor_fx_invoices_paid_at,
        sum(case 
                when contract_id > 0 and root_invoice_id is not null and currency != payment_currency then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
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
                when contract_id < 0 and root_invoice_id is not null and currency != payment_currency then 1
                else 0 
            end) as count_deel_fx_invoices_paid_at,
        sum(case 
                when contract_id < 0 and root_invoice_id is not null and currency != payment_currency then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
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
                when root_invoice_id is null and currency != payment_currency then 1
                else 0 
            end) as count_mass_pay_fx_invoices_paid_at,
        sum(case 
                when root_invoice_id is null and currency != payment_currency then amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)
                else 0 
            end) as sum_mass_pay_fx_invoices_paid_at_usd
    from {{ active_snapshot('invoices_snapshot') }}
    where 
        status = 'paid'
        and paid_at is not null
    group by 1,2
    order by 1,2
),

first_full_outer as (
    select
        -- Groupings, should only duplicate columns here
        coalesce(acc.date, acce.date) as day,
        coalesce(acc.client_id, acce.client_id) as client_id,
        case
            when day = last_day(day) and date_trunc('month', day) != date_trunc('month', current_date()) then 1
            when day = current_date() then 1
            else 0
        end as is_month_last_day_or_now,
        -- Contracts
        case when acc.count_total_contracts_active <= 1 then '1'
             when acc.count_total_contracts_active <= 5 then '2-5'
             when acc.count_total_contracts_active <= 10 then '6-10'
             when acc.count_total_contracts_active <= 50 then '11-50'
             when acc.count_total_contracts_active <= 100 then '51-100'
             when acc.count_total_contracts_active <= 200 then '101-200'
             when acc.count_total_contracts_active <= 500 then '201-500'
             else '500+' end as client_buckets,
        coalesce(acc.count_total_contracts_active, 0) as count_total_contracts_active,
        coalesce(acc.count_unique_contracts_active, 0) as count_unique_contracts_active,
        coalesce(acc.count_eor_contracts_active, 0) as count_eor_contracts_active,
        coalesce(acc.count_exclusive_eor_contracts_active, 0) as count_exclusive_eor_contracts_active,
        coalesce(acc.count_nonexclusive_eor_contracts_active, 0) as count_nonexclusive_eor_contracts_active,
        coalesce(acc.count_milestone_contracts_active, 0) as count_milestone_contracts_active,
        coalesce(acc.count_fixed_contracts_active, 0) as count_fixed_contracts_active,
        coalesce(acc.count_payg_contracts_active, 0) as count_payg_contracts_active,
        coalesce(acc.count_shield_msas_active, 0) as count_shield_msas_active,
        -- Contracts effective
        coalesce(acce.count_eor_contracts_effective, 0) as count_eor_contracts_effective,
        coalesce(acce.count_exclusive_eor_contracts_effective, 0) as count_exclusive_eor_contracts_effective,
        coalesce(acce.count_nonexclusive_eor_contracts_effective, 0) as count_nonexclusive_eor_contracts_effective
    from
        active_client_contracts acc
        full outer join active_client_contracts_effective acce
            on acc.date = acce.date
            and acc.client_id = acce.client_id
    order by 1 desc, 2
)

select
    -- Groupings, should only duplicate columns here
    coalesce(ffo.day, cip.date) as day,
    coalesce(ffo.client_id, cip.client_id) as client_id,
    ffo.is_month_last_day_or_now,
    -- Contracts
    ffo.client_buckets,
    ffo.count_total_contracts_active,
    ffo.count_unique_contracts_active,
    ffo.count_eor_contracts_active,
    ffo.count_exclusive_eor_contracts_active,
    ffo.count_nonexclusive_eor_contracts_active,
    ffo.count_milestone_contracts_active,
    ffo.count_fixed_contracts_active,
    ffo.count_payg_contracts_active,
    ffo.count_shield_msas_active,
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
    full outer join client_invoices_paid_at cip
        on ffo.day = cip.date
        and ffo.client_id = cip.client_id
