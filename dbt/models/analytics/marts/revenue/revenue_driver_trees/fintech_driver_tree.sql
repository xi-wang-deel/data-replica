-- fintech_driver_tree.sql

{{
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['hourly', 'revenue'],
) }}

with invoice as (
    select
        date_trunc('month', i.issued_at) as revenue_month,
        i.profile_id as parent_profile,
        child.organization_id,
        i.invoice_id as parent_invoice,
        count(distinct case when child.currency != child.payment_currency then child.invoice_id end) as total_fx_invoices,
        count(case when child.currency = child.payment_currency then child.invoice_id end) as total_non_fx_invoices,
        count(distinct case when child.currency != child.payment_currency then child.transaction_id end) as total_fx_transactions,
        count(child.invoice_id) as total_invoices,
        round(coalesce(sum(case when child.currency != child.payment_currency then child.amount_usd end), 0), 2) as sum_amount_usd_fx,
        sum(i.exchange_fee) as exchange_fee,
        avg(child.conversion_rate) as fx_rate
    from
        {{ ref('int_payment_statements') }} as i
        inner join {{ ref('int_child_invoices') }} as child
            on i.invoice_id = child.parent_invoice_id
    where
        i.is_parent_invoice = true
        and i.status = 'paid'
        and (
            i.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
            or i.type is null
        )
    group by 1, 2, 3, 4
),

rev as (
    select
        date_trunc('month', revenue_date) as revenue_month,
        profile_id,
        organization_id,
        invoice_id,
        round(sum(revenue_in_usd), 2) as revenue_usd
    from {{ ref('fact_revenues') }}
    where revenue_stream_id = 16
    group by 1, 2, 3, 4
),

base_by_organization as (
    select
        rev.revenue_month::date as mth_to_analyze,
        rev.profile_id as profile_id,
        round(sum(rev.revenue_usd), 2) as revenue_usd,
        round(sum(invoice.total_fx_invoices), 2) as total_fx_invoices,
        round(sum(invoice.total_non_fx_invoices), 2) as total_non_fx_invoices,
        round(div0null(sum(invoice.sum_amount_usd_fx), sum(invoice.total_fx_invoices)), 2) as amount_usd_fx_per_invoice,
        round(avg(invoice.fx_rate), 3) as fx_rate,
        round(sum(invoice.total_fx_transactions), 2) as total_fx_transactions,
        sum(invoice.exchange_fee) as exchange_fee,
        sum(invoice.sum_amount_usd_fx) as sum_amount_usd_fx
    from
        rev
        left join invoice
            on
                rev.revenue_month = invoice.revenue_month
                and rev.organization_id = invoice.organization_id
                and rev.profile_id = invoice.parent_profile
                and rev.invoice_id = invoice.parent_invoice
    group by 1, 2
),

previous_and_next_revenue as (
    select
        profile_id,
        mth_to_analyze,
        --revenue
        case
            when lag(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze - interval '1 month'
                then lag(revenue_usd) over (partition by profile_id order by mth_to_analyze)
        end as previous_revenue,
        revenue_usd,
        case
            when lead(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze + interval '1 month'
                then lead(revenue_usd) over (partition by profile_id order by mth_to_analyze)
        end as next_revenue,
        --total fx invoices
        case
            when lag(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze - interval '1 month'
                then lag(total_fx_invoices) over (partition by profile_id order by mth_to_analyze)
        end as previous_total_fx_invoices,
        total_fx_invoices,
        case
            when lead(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze + interval '1 month'
                then lead(total_fx_invoices) over (partition by profile_id order by mth_to_analyze)
        end as next_total_fx_invoices,
        --total non fx invoices
        case
            when lag(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze - interval '1 month'
                then lag(total_non_fx_invoices) over (partition by profile_id order by mth_to_analyze)
        end as previous_total_non_fx_invoices,
        total_non_fx_invoices,
        case
            when lead(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze + interval '1 month'
                then lead(total_non_fx_invoices) over (partition by profile_id order by mth_to_analyze)
        end as next_total_non_fx_invoices,
        --amount_usd_fx_per_invoice
        case
            when lag(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze - interval '1 month'
                then lag(amount_usd_fx_per_invoice) over (partition by profile_id order by mth_to_analyze)
        end as previous_amount_usd_fx_per_invoice,
        amount_usd_fx_per_invoice,
        case
            when lead(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze + interval '1 month'
                then lead(amount_usd_fx_per_invoice) over (partition by profile_id order by mth_to_analyze)
        end as next_amount_usd_fx_per_invoice,
        --fx_rate
        case
            when lag(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze - interval '1 month'
                then lag(fx_rate) over (partition by profile_id order by mth_to_analyze)
        end as previous_fx_rate,
        fx_rate,
        case
            when lead(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze + interval '1 month'
                then lead(fx_rate) over (partition by profile_id order by mth_to_analyze)
        end as next_fx_rate,
        --total fx transactions
        case
            when lag(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze - interval '1 month'
                then lag(total_fx_transactions) over (partition by profile_id order by mth_to_analyze)
        end as previous_total_fx_transactions,
        total_fx_transactions,
        case
            when lead(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze + interval '1 month'
                then lead(total_fx_transactions) over (partition by profile_id order by mth_to_analyze)
        end as next_total_fx_transactions,
        --exchange_fee
        case
            when lag(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze - interval '1 month'
                then lag(exchange_fee) over (partition by profile_id order by mth_to_analyze)
        end as previous_exchange_fee,
        exchange_fee,
        case
            when lead(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze + interval '1 month'
                then lead(exchange_fee) over (partition by profile_id order by mth_to_analyze)
        end as next_exchange_fee,
        --sum_amount_fx
        case
            when lag(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze - interval '1 month'
                then lag(sum_amount_usd_fx) over (partition by profile_id order by mth_to_analyze)
        end as previous_sum_amount_usd_fx,
        sum_amount_usd_fx,
        case
            when lead(mth_to_analyze) over (partition by profile_id order by mth_to_analyze) = mth_to_analyze + interval '1 month'
                then lead(sum_amount_usd_fx) over (partition by profile_id order by mth_to_analyze)
        end as next_sum_amount_usd_fx
    from base_by_organization
    order by 2
),

union_data as (
    select
        profile_id,
        mth_to_analyze,
        --revenue
        previous_revenue,
        revenue_usd,
        next_revenue,
        --total fx invoices
        previous_total_fx_invoices,
        total_fx_invoices,
        next_total_fx_invoices,
        --total non fx invoices
        previous_total_non_fx_invoices,
        total_non_fx_invoices,
        next_total_non_fx_invoices,
        --amount_usd_fx_per_invoice
        previous_amount_usd_fx_per_invoice,
        amount_usd_fx_per_invoice,
        next_amount_usd_fx_per_invoice,
        --fx_rate
        previous_fx_rate,
        fx_rate,
        next_fx_rate,
        --total fx transactions
        previous_total_fx_transactions,
        total_fx_transactions,
        next_total_fx_transactions,
        --exchange_fee
        previous_exchange_fee,
        exchange_fee,
        next_exchange_fee,
        --sum amount usd fx
        previous_sum_amount_usd_fx,
        sum_amount_usd_fx,
        next_sum_amount_usd_fx
    from previous_and_next_revenue

    union

    select
        profile_id,
        mth_to_analyze + interval '1 month' as mth_to_analyze,
        --revenue
        revenue_usd as previous_revenue,
        next_revenue as revenue_usd,
        -1 as next_revenue,
        --total fx invoices
        total_fx_invoices as previous_total_fx_invoices,
        next_total_fx_invoices as total_fx_invoices,
        -1 as next_total_fx_invoices,
        --total non fx invoices
        total_non_fx_invoices as previous_total_non_fx_invoices,
        next_total_non_fx_invoices as total_non_fx_invoices,
        -1 as next_total_non_fx_invoices,
        --amount_usd_fx_per_invoice
        amount_usd_fx_per_invoice as previous_amount_usd_fx_per_invoice,
        next_amount_usd_fx_per_invoice as amount_usd_fx_per_invoice,
        -1 as next_amount_usd_fx_per_invoice,
        --fx_rate
        fx_rate as previous_fx_rate,
        next_fx_rate as fx_rate,
        -1 as next_fx_rate,
        --total fx transactions
        total_fx_transactions as previous_total_fx_transactions,
        next_total_fx_transactions as total_fx_transactions,
        -1 as next_total_fx_transactions,
        --exchange_fee
        exchange_fee as previous_exchange_fee,
        next_exchange_fee as exchange_fee,
        -1 as next_exchange_fee,
        --sum amount usd fx
        sum_amount_usd_fx as previous_sum_amount_usd_fx,
        next_sum_amount_usd_fx as sum_amount_usd_fx,
        -1 as next_sum_amount_usd_fx
    from previous_and_next_revenue
    where next_revenue is null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['mth_to_analyze', 'profile_id']) }} as unique_key,
        to_char(mth_to_analyze, 'YYYY-MM') as mth_to_analyse,
        mth_to_analyze as mth_to_analyse_date,
        profile_id,
        revenue_usd,
        previous_revenue,
        revenue_usd - previous_revenue as revenue_impact,
        total_fx_invoices,
        previous_total_fx_invoices,
        amount_usd_fx_per_invoice,
        previous_amount_usd_fx_per_invoice,
        fx_rate,
        previous_fx_rate,
        total_fx_transactions,
        previous_total_fx_transactions,
        exchange_fee,
        previous_exchange_fee,
        sum_amount_usd_fx,
        previous_sum_amount_usd_fx,
        ---case when statement for level 1
        case
            when (
                coalesce(revenue_usd, 0) = 0
                and coalesce(previous_revenue, 0) > 0
            ) -- this means current revenue is zero and previous revenue is higher than zero or
            or (revenue_usd < previous_revenue) then '1) Negative' --previous revenue higher than current revenue will result in negative
            when (
                coalesce(revenue_usd, 0) > 0
                and coalesce(previous_revenue, 0) = 0
            ) -- this means current revenue higher zero and previous revenue is zero or
            or (revenue_usd > previous_revenue) then '2) Positive' -- current revenue higher than previous revenue
            when coalesce(revenue_usd, 0) = coalesce(previous_revenue, 0) then '3) The same' -- current revenue equals to previous revenue
        end as level_1,
        --case when statement for level 2
        case
            when
                revenue_usd < previous_revenue
                and total_fx_invoices < previous_total_fx_invoices then '1.1) Number of fx invoices decreased'
            when
                revenue_usd < previous_revenue
                and amount_usd_fx_per_invoice < previous_amount_usd_fx_per_invoice then '1.2) Amount per fx invoice down'
            when
                revenue_usd < previous_revenue
                and total_fx_transactions < previous_total_fx_transactions then '1.3) total fx transactions down'
            when
                revenue_usd < previous_revenue
                and exchange_fee < previous_exchange_fee then '1.4) Amount of exchange fee was decreased'
            when
                revenue_usd < previous_revenue
                and fx_rate < previous_fx_rate then '1.5) FX rate down'
            when
                revenue_usd is null
                and previous_revenue is not null
                and total_fx_invoices is null then '1.6) No fx invoices'
            when
                revenue_usd is not null
                and previous_revenue is null then '2.1) New profiles'
            when
                revenue_usd > previous_revenue
                and total_fx_invoices > previous_total_fx_invoices then '2.2) Number of fx invoices increased'
            when
                revenue_usd > previous_revenue
                and amount_usd_fx_per_invoice > previous_amount_usd_fx_per_invoice then '2.3) Amount per fx invoice up'
            when
                revenue_usd > previous_revenue
                and total_fx_transactions > previous_total_fx_transactions then '2.4) Total fx transactions up'
            when
                revenue_usd > previous_revenue
                and exchange_fee > previous_exchange_fee then '2.5) Amount of exchange fee was increased'
            when
                revenue_usd > previous_revenue
                and fx_rate > previous_fx_rate then '2.6) FX rate up'
            when revenue_usd = previous_revenue then '3) The same'
            else 'Unknown'
        end as level_2
    from
        union_data
    where mth_to_analyze <= date_trunc('month', current_date())
)

select *
from final
