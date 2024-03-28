---int_activation_payable_contracts.sql
{{
  config(
    materialized = 'view',
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with dim_date as (
    select distinct date_trunc('month', date)::date as date_month
    from {{ ref('dim_date') }}
),

payables as (
    select distinct
        issued_month::date as issued_month,
        contract_id
    from {{ ref('int_contract_payable_monthly') }}
    where invoices_payable > 0
),

payable_dates as (
    select
        contract_id,
        min(issued_month)::date as min_payable_month,
        dateadd(month, 1, to_date(max(issued_month)::date)) as max_payable_month
    from payables
    group by 1
),

--the spine here is conecting the dim_date with revenue dates, so will create
--one line per month during the whole period that the contract generates revenue defined at revenue_dates CTE
--so we can have visibility of the whole journey of the contract in terms of revenue
spine as (
    select
        d.date_month,
        p.contract_id
    from dim_date as d
        left join payable_dates as p
            on d.date_month between p.min_payable_month and p.max_payable_month
),



final as (
    select
        {{ dbt_utils.generate_surrogate_key(['s.date_month','s.contract_id']) }}
            as payable_activation_key,
        s.date_month,
        s.contract_id,
        coalesce(p.contract_id, false) as is_payable,
        --lag to bring the previous month status regarding if it's payable
        coalesce(lag(is_payable, 1) over (partition by s.contract_id order by s.date_month asc), false)
            as previous_payable_cont,
        --lead to bring the next month status regarding payable
        lead(is_payable, 1) over (partition by s.contract_id order by s.date_month asc)
            as next_payable_cont,
        --if the contract is a payable on the actual month and not in the previous,
        -- it will classify the contract as activated payable for the actual month
        coalesce(
            previous_payable_cont = false
            and is_payable = true, false
        ) as is_payable_activated,
        --if the contract is a payable on the actual month and not in the next,
        -- it will classify the contract as deactivated payable for the actual month
        coalesce(
            next_payable_cont = false
            and is_payable = true, false)
            as is_payable_deactivated
    from
        spine as s
        left join payables as p
            on
                s.contract_id = p.contract_id
                and s.date_month = p.issued_month

)

select * from final
