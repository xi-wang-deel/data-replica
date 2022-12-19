-- int_legalpad_customer_acquisition_cost.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    unique_key = 'cac_surrogate_key',
    tags = ['legalpad']
  )
}}

with date_channel_spine as (
    select distinct
        month,
        channel_category
    from
        {{ ref("int_legalpad_sales_conversions_base")}}
),

sum_leads_by_month as (
    select
        month,
        sum(num_leads_created) as num_leads_created,
        sum(num_opps_created) as num_opps_created,
        sum(num_opps_booked) as num_opps_booked
    from
        {{ ref("int_legalpad_sales_conversions_base")}}
    group by month
),

general_expense_summary as (
    select
        accounting_period,
        total_expenses
    from
        {{ ref("int_netsuite_legalpad_sales_marketing_expenses") }}
    where
        channel_category = 'General'
),

general_expense_allocation as (
    select
        sl.month,
        sl.num_leads_created,
        sl.num_opps_created,
        sl.num_opps_booked,
        lp.total_expenses as general_expenses,
        nullif(general_expenses, 0) / nullif(sl.num_leads_created, 0)  as ge_cost_per_lead,
        nullif(general_expenses, 0) / nullif(sl.num_opps_created, 0) as ge_cost_per_opp,
        nullif(general_expenses, 0) / nullif(sl.num_opps_booked, 0) as ge_cost_per_deal
    from
        sum_leads_by_month as sl
        inner join general_expense_summary as lp
            on lp.accounting_period = sl.month
),

leads_and_expenses_by_month as (
    select
        d.month,
        d.channel_category,
        lp.channel_category as cost_channel_category,
        ls.num_leads_created,
        ge.ge_cost_per_lead,
        case
            when d.channel_category != 'General' then nullif(lp.total_expenses, 0) / nullif(ls.num_leads_created, 0)
            else 0
        end as specific_cost_per_lead,
        ls.num_opps_created,
        ge.ge_cost_per_opp,
        case
            when d.channel_category != 'General' then nullif(lp.total_expenses, 0) / nullif(ls.num_opps_created, 0)
            else 0
        end as specific_cost_per_opp,
        ls.num_opps_booked,
        ge.ge_cost_per_deal,
        case
            when d.channel_category != 'General' then nullif(lp.total_expenses, 0) / nullif(ls.num_opps_booked, 0)
            else 0
        end as specific_cost_per_deal,
        lp.total_expenses
    from date_channel_spine as d
        left join {{ ref("int_legalpad_sales_conversions_base")}} as ls
            on ls.month = d.month
                and ls.channel_category = d.channel_category
        left join {{ ref("int_netsuite_legalpad_sales_marketing_expenses") }} as lp
            on lp.accounting_period = d.month
                and lp.channel_category = d.channel_category
        left join general_expense_allocation as ge
            on ge.month = d.month
    order by d.month
),

cac_by_month_channel as (
    select
        {{ dbt_utils.surrogate_key(['month', 'channel_category']) }} as cac_surrogate_key,
        month,
        channel_category,
        num_leads_created,
        ge_cost_per_lead + specific_cost_per_lead as cost_per_lead,
        num_opps_created,
        ge_cost_per_opp + specific_cost_per_opp as cost_per_opp,
        num_opps_booked as num_deals_booked,
        ge_cost_per_deal + specific_cost_per_deal as cost_per_deal
    from
        leads_and_expenses_by_month as le
)

select *
from cac_by_month_channel