{{ 
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_driver_tree',
    tags = ['hourly', 'revenue'],
) }}

with invoice as (
    select
        date_trunc('month', i.issued_at) as revenue_month,
        i.client_profile_id as parent_profile,
        child.organization_id,
        i.invoice_id as parent_invoice,
        count(distinct case when child.currency != child.payment_currency then child.invoice_id end) as total_fx_invoices,
        count(case when child.currency = child.payment_currency then child.invoice_id end) as total_non_fx_invoices,
        count(distinct case when child.currency != child.payment_currency then child.transaction_id end) as total_fx_transactions,
        count(child.invoice_id) as total_invoices,
        round(ifnull(sum(case when child.currency != child.payment_currency then child.amount_usd end),0),2) as sum_amount_usd_fx,
        round(ifnull(sum(case when child.currency = child.payment_currency then child.amount_usd end),0),2) as sum_amount_usd_non_fx,
        round(sum(child.amount_usd),2) as sum_amount_usd,
        sum(i.exchange_fee) as exchange_fee,
        avg(child.fx_rate) as fx_rate
    from
        {{ ref('fact_invoices') }} as i
        join {{ ref('fact_invoices') }} as child
            on i.invoice_id = child.parent_invoice_id
    where
        i.is_parent_invoice = true
        and i.status = 'paid'
        and (i.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
            or i.type is null) --and i.client_profile_id = 54458 and revenue_month = '2022-06-01'--and child.client_profile_id = 255308
    group by 1, 2, 3, 4
),

rev as (
    select
        date_trunc('month', revenue_date) as revenue_month,
        profile_id,
        organization_id,
        invoice_id,
        round(sum(revenue_in_usd),2) as revenue_usd
    from {{ ref('fact_revenues') }}
    where revenue_stream_id = 16
    group by 1, 2, 3, 4
),

base_by_organization as (
    select
        rev.revenue_month::date as mth_to_analyze,
        invoice.parent_profile as profile_id,
        invoice.organization_id,
        round(sum(rev.revenue_usd),2) as revenue_usd,
        round(sum(invoice.total_fx_invoices),2) as total_fx_invoices,
        round(sum(invoice.total_non_fx_invoices),2) as total_non_fx_invoices,
        round(sum(invoice.sum_amount_usd_fx),2) as sum_amount_usd_fx,
        round(sum(invoice.sum_amount_usd_non_fx),2) as sum_amount_usd_non_fx,
        round(div0null(sum(invoice.sum_amount_usd_fx), sum(invoice.total_fx_invoices)),2) as amount_usd_fx_per_invoice,
        round(avg(invoice.fx_rate),3) as fx_rate,
        round(sum(invoice.total_fx_transactions),2) as total_fx_transactions,
        sum(invoice.exchange_fee) as exchange_fee
    from
        rev
        join invoice
            on invoice.revenue_month = rev.revenue_month
            and invoice.organization_id = rev.organization_id
            and invoice.parent_profile = rev.profile_id
            and invoice.parent_invoice = rev.invoice_id
    group by 1, 2, 3
),

final as (
    select
        curr.mth_to_analyze,
        curr.organization_id,
        curr.profile_id,
        curr.revenue_usd,
        prev.revenue_usd as previous_revenue,
        curr.revenue_usd - prev.revenue_usd as revenue_impact,
        curr.total_fx_invoices,
        prev.total_fx_invoices as previous_total_fx_invoices,
        curr.amount_usd_fx_per_invoice,
        prev.amount_usd_fx_per_invoice as previous_amount_usd_fx_per_invoice,
        curr.fx_rate,
        prev.fx_rate as previous_fx_rate,
        curr.total_fx_transactions,
        prev.total_fx_transactions as previous_fx_transactions,
        curr.exchange_fee,
        prev.exchange_fee as previous_exchange_fee,
    ---case when statement for level 1
        case
            when curr.revenue_usd = 0
                and previous_revenue is not null
                and previous_revenue > 0 then '1) Negative'
            when curr.revenue_usd is null
                and previous_revenue is not null
                and previous_revenue > 0 then '1) Negative'
            when curr.revenue_usd < previous_revenue then '1) Negative'
            when curr.revenue_usd is not null
                and curr.revenue_usd > 0
                and previous_revenue = 0 then '2) Positive'
            when curr.revenue_usd is not null
                and curr.revenue_usd > 0
                and previous_revenue is null then '2) Positive'
            when curr.revenue_usd > previous_revenue then '2) Positive'
            when curr.revenue_usd = previous_revenue then '3) The same'
            when curr.revenue_usd is null
                 or curr.revenue_usd = 0
                 and previous_revenue = 0
                 or previous_revenue is null then '3) The same'
        end as level_1,
--case when statement for level 2
        case
            when curr.revenue_usd < previous_revenue
                and curr.total_fx_invoices < previous_total_fx_invoices then '1.1) Number of fx invoices decreased'
            when curr.revenue_usd < previous_revenue
                and curr.amount_usd_fx_per_invoice < previous_amount_usd_fx_per_invoice then '1.2) Amount per fx invoice down'
            when curr.revenue_usd < previous_revenue
                and curr.total_fx_transactions < previous_fx_transactions then '1.3) total fx transactions down'
            when curr.revenue_usd < previous_revenue
                and curr.exchange_fee < previous_exchange_fee then '1.4) Amount of exchange fee was decreased'
            when curr.revenue_usd < previous_revenue
                and curr.fx_rate < previous_fx_rate then '1.5) FX rate down'
            when curr.revenue_usd is null
                and previous_revenue is not null
                and curr.total_fx_invoices is null then '1.6) No fx invoices'
            when curr.revenue_usd is not null
                and previous_revenue is null then '2.1) New profiles'
            when curr.revenue_usd > previous_revenue
                and curr.total_fx_invoices > previous_total_fx_invoices then '2.2) Number of fx invoices increased'
            when curr.revenue_usd > previous_revenue
                and curr.amount_usd_fx_per_invoice > previous_amount_usd_fx_per_invoice then '2.3) Amount per fx invoice up'
            when curr.revenue_usd > previous_revenue
                and curr.total_fx_transactions > previous_fx_transactions then '2.4) Total fx transactions up'
            when curr.revenue_usd > previous_revenue
                and curr.exchange_fee > previous_exchange_fee then '2.5) Amount of exchange fee was increased'
            when curr.revenue_usd > previous_revenue
                and curr.fx_rate > previous_fx_rate then '2.6) FX rate up'
            when curr.revenue_usd = previous_revenue then '3) The same'
            else 'Unknown'
        end as level_2
    from
        base_by_organization as curr
        left join base_by_organization as prev
            on curr.organization_id = prev.organization_id
            and curr.profile_id = prev.profile_id
            and  curr.mth_to_analyze = prev.mth_to_analyze + interval '1 month'
    where curr.mth_to_analyze <= date_trunc('month',current_date())
)

select *
from final
