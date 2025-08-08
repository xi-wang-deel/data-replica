-- int_sales_crediting_arr_incremental_based.sql
-- used for peo, engage, usp, shield payg, gp, comp
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with crediting_seed as (select * from {{ ref('crediting_value_rev_streams') }}
),

distinct_crediting_seed as (
    select
        revenue_stream_id,
        min(is_payment_credit_date) as is_payment_credit_date
    from crediting_seed
    group by 1
), -- needed as we have multiple crediting value rules for one rev stream

frb as (
    select
        i.time_to_pay_hours,
        i.is_paid_within_x_hours,
        i.is_payment_settled,
        case
            when cs.is_payment_credit_date and not i.is_within_payment_window and not i.is_paid_within_x_hours then i.money_received_at
            else rb.sales_revenue_date
        end as crediting_sales_revenue_date,
        rb.revenue_date,
        rb.organization_id::int::text as organization_id,
        rb.contract_id::int::text as contract_id,
        rb.revenue_stream_id::int::text as revenue_stream_id,
        rb.revenue_in_usd
    from {{ ref('fact_revenues_base') }} as rb

        left join {{ ref('int_sales_invoice_settlement') }} as i
            on rb.invoice_id = i.invoice_id

        left join distinct_crediting_seed as cs
            on rb.revenue_stream_id = cs.revenue_stream_id
    where
        i.is_payment_settled
        or i.is_within_payment_window
),

monthly_revenue as (
    select
        frb.organization_id,
        frb.contract_id,
        frb.revenue_stream_id,
        date_trunc(month, frb.crediting_sales_revenue_date) as mrr_month,
        max(frb.crediting_sales_revenue_date) as monthly_sales_rev_date,
        -- gp looks at the largest fee payment per month
        max(
            case
                when frb.revenue_stream_id in (36, 137, 138, 145) then frb.revenue_in_usd
            end
        ) as max_monthly_revenue_in_usd,
        sum(frb.revenue_in_usd) as monthly_revenue_in_usd
    from frb
        left join {{ ref('int_sales_crediting_arr_contracts') }} as c
            on frb.contract_id = c.contract_id
    where
        frb.revenue_stream_id in (5, 115, 63, 36, 137, 138, 145, 179)
        and (c.contract_type_group is null or c.contract_type_group != 'fixed')
        and frb.crediting_sales_revenue_date is not null

    group by all
),

-- some contracts can have multiple invoices and payments per month
-- need separate aggregation on both issued and paid date
multi_payments as (
    select
        organization_id,
        contract_id,
        revenue_stream_id,
        date_trunc(month, revenue_date) as mrr_month,
        crediting_sales_revenue_date::date as payment_date,
        sum(revenue_in_usd) as fee_mrr
    from frb
    where revenue_stream_id in (46, 73)
    group by all
),

agg_payments as (
    select
        * exclude (fee_mrr),
        null as max_monthly_revenue_in_usd,
        sum(fee_mrr)
            over (
                partition by revenue_stream_id, organization_id, contract_id, mrr_month
                order by payment_date rows between unbounded preceding and current row
            ) as monthly_revenue_in_usd
    from multi_payments
),

unioned_revenue as (
    select * from monthly_revenue

    union all

    select * from agg_payments
),

incremental_mrr as ( -- Gets the incremental MRR upon each payment in reference to the MRR month
    select
        u.*,
        c.comparison_revenue_stream_id,
        c.contract_category,
        c.crediting_value_rule,

        coalesce(u.max_monthly_revenue_in_usd, u.monthly_revenue_in_usd) as monthly_revenue_usd,
        coalesce(
            max(monthly_revenue_usd)
                over (
                    partition by u.organization_id, u.contract_id, c.comparison_revenue_stream_id
                    order by u.mrr_month rows between unbounded preceding and 1 preceding
                ), 0
        )
            as credited_mrr_to_date,
        iff(monthly_revenue_usd > credited_mrr_to_date, monthly_revenue_usd - credited_mrr_to_date, 0) as incremental_mrr
    from unioned_revenue as u
        left join crediting_seed as c
            on u.revenue_stream_id = c.revenue_stream_id

    where
        c.crediting_value_rule != 'shield_fixed'  --both shield_payg and fixed have the same rev_stream_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'organization_id', 'contract_id', 'crediting_value_rule', 'monthly_sales_rev_date', 'mrr_month']) }}
            as uid,
        organization_id,
        contract_id,
        contract_category,
        revenue_stream_id,
        crediting_value_rule,
        monthly_sales_rev_date::date as crediting_date,
        incremental_mrr as crediting_mrr
    from incremental_mrr
    where
        crediting_mrr > 0 and monthly_sales_rev_date >= '2024-12-01'
)

select * from final
