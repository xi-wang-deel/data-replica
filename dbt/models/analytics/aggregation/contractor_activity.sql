{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "aggregation",
    tags = ["aggregation", "transform"]
)}}

with active_contractor_contracts as (
    select 
        d.date,
        c.contractor_id,
        count(*) as count_total_contracts_active,
        count(distinct c.client_id) as count_unique_contracts_active,
        sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active,
        sum(case when contract_type = 'payg_milestones' then 1 else 0 end) as count_milestone_contracts_active,
        sum(case when contract_type = 'ongoing_time_based' then 1 else 0 end) as count_fixed_contracts_active,
        sum(case when contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 1 else 0 end) as count_payg_contracts_active
    from 
        {{ ref('dim_date') }} d
        left join {{ ref('public_contracts') }} c 
            on greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
            and (c.completed_at >= d.date or c.completed_at is null)  -- finished or still 'in_progress'
            and c.id > 0
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and (
                (c.contract_status in ('in_progress', 'processing_payment', 'waiting_for_client_payment'))
                or (c.contract_status in ('completed', 'cancelled', 'user_cancelled') 
                    and c.completed_at is not null)
                )
        left join {{ ref('public_profiles') }} p
            on c.contractor_id = p.id
    where 
        d.date <= current_date()
        and p.profile_type = 'contractor'
        and c.id > 0
    group by 1,2
    order by 1,2
),

contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contractor_id,
        count(*) as count_contractor_invoices_paid_at,
        sum(amount / coalesce(rates['rates'][currency],1)::numeric(38,8)) as sum_contractor_invoices_paid_at_usd,
        sum(case
                when currency <> payment_currency then 1 
                else 0 
            end) as count_contractor_fx_invoices_paid_at,
        sum(case
                when currency <> payment_currency then amount / coalesce(rates['rates'][currency],1)::numeric(38,8)
                else 0 
            end) as sum_contractor_fx_invoices_paid_at_usd
    from {{ ref('public_invoices') }}
    where 
        status = 'paid'
        and paid_at is not null
        and contract_id > 0
        and root_invoice_id is not null
    group by 1,2
    order by 1,2
)

select
    -- Groupings, should only duplicate columns here
    coalesce(acc.date, cipa.date) as day,
    coalesce(acc.contractor_id, cipa.contractor_id) as contractor_id,
    case
        when day = last_day(day) then 1
        when day = current_date() - 1 then 1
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
    coalesce(count_contractor_invoices_paid_at, 0) as count_contractor_invoices_paid_at,
    coalesce(sum_contractor_invoices_paid_at_usd, 0) as sum_contractor_invoices_paid_at_usd,
    coalesce(count_contractor_fx_invoices_paid_at, 0) as count_contractor_fx_invoices_paid_at,
    coalesce(sum_contractor_fx_invoices_paid_at_usd, 0) as sum_contractor_fx_invoices_paid_at_usd
from 
    active_contractor_contracts acc
    full outer join contractor_invoices_paid_at cipa 
        on acc.date = cipa.date
        and acc.contractor_id = cipa.contractor_id
order by 1 desc, 2
