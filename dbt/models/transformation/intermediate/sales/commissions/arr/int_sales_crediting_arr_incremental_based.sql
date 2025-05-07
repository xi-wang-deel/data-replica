-- int_sales_crediting_arr_incremental_based.sql
-- used for peo, engage, usp, shield payg, gp, hris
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
        rb.* exclude (revenue_stream_id),
        rb.revenue_stream_id::int as revenue_stream_id -- temp fix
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
        frb.contract_id::int as contract_id,
        frb.revenue_stream_id,
        date_trunc(month, frb.crediting_sales_revenue_date) as mrr_month,
        max(frb.crediting_sales_revenue_date) as monthly_sales_rev_date,
        -- gp looks at the largest fee payment per month
        max(
            case
                when frb.revenue_stream_id in (36, 137, 138, 145) then frb.revenue_in_usd
                when frb.revenue_stream_id = 46 then (frb.revenue_in_usd * 2) --invoiced 2x per month
            end
        ) as max_monthly_revenue_in_usd,
        sum(frb.revenue_in_usd) as monthly_revenue_in_usd
    from frb
        left join {{ ref('int_sales_crediting_arr_contracts') }} as c
            on frb.contract_id = c.contract_id
    where
        frb.revenue_stream_id in (5, 115, 63, 36, 46, 137, 138, 145)
        and (c.contract_type_group is null or c.contract_type_group != 'fixed')
        and frb.crediting_sales_revenue_date is not null

    group by all
),

-- peo needs splitting onto it's own due to aggrgating on both issued and paid date
peo_payments as (
    select
        organization_id,
        contract_id,
        revenue_stream_id,
        date_trunc(month, revenue_date) as mrr_month,
        crediting_sales_revenue_date::date as payment_date,
        sum(revenue_in_usd) as fee_mrr
    from frb
    where revenue_stream_id = 73
    group by all
),

agg_peo as (
    select
        * exclude (fee_mrr),
        null as max_monthly_revenue_in_usd,
        sum(fee_mrr)
            over (partition by organization_id, mrr_month order by payment_date rows between unbounded preceding and current row)
            as monthly_revenue_in_usd
    from peo_payments
),

unioned_revenue as (
    select * from monthly_revenue

    union all

    select * from agg_peo
),

incremental_mrr as ( -- Gets the incremental MRR upon each payment in reference to the MRR month
    select
        u.*,
        c.comparison_revenue_stream_id,
        c.contract_category,
        c.crediting_value_rule,

        coalesce(u.max_monthly_revenue_in_usd, u.monthly_revenue_in_usd) as monthly_revenue_usd,
        coalesce(
            case
                when u.revenue_stream_id = 73
                    then -- peo uses just org_id for aggregation
                        max(u.monthly_revenue_in_usd)
                            over (
                                partition by u.organization_id, c.comparison_revenue_stream_id
                                order by u.mrr_month rows between unbounded preceding and 1 preceding
                            )
                else max(monthly_revenue_usd)
                    over (
                        partition by u.organization_id, u.contract_id, c.comparison_revenue_stream_id
                        order by u.mrr_month rows between unbounded preceding and 1 preceding
                    )
            end, 0
        )
            as credited_mrr_to_date,
        iff(monthly_revenue_usd > credited_mrr_to_date, monthly_revenue_usd - credited_mrr_to_date, 0) as incremental_mrr
    from unioned_revenue as u
        left join crediting_seed as c
            on u.revenue_stream_id = c.revenue_stream_id

    where
        c.crediting_value_rule != 'shield_fixed'  --both shield_payg and fixed have the same rev_stream_id
),

incremental_mrr_crediting as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'organization_id', 'contract_id', 'crediting_value_rule', 'monthly_sales_rev_date', 'mrr_month']) }}
            as uid,
        organization_id,
        contract_id,
        contract_category,
        revenue_stream_id,
        crediting_value_rule,
        monthly_sales_rev_date as crediting_date,
        incremental_mrr as crediting_mrr
    from incremental_mrr
    where
        crediting_mrr > 0
),

-- the below is used for HRIS incremental crediting
int_organization_contracts_monthly as (
    select
        reporting_month,
        organization_id::numeric as organization_id,
        sum(contracts_active_monthly) as total_contracts_active
    from {{ ref('int_organization_contracts_monthly') }}
    where organization_id != 'no_organization_attributed'
    group by all
),

hris_usage as ( -- Supporting CTE to get the % of HRIS adoption per organization on the last day of each month
    select
        date_trunc('month', hr.snapshot_date) as crediting_month,
        cast(hr.organization_id as string) as organization_id, --update org id back to string so it wont impact downstream snapshot table
        hr.snapshot_date as reporting_date,
        hr.active_count,
        div0(hr.active_count, oa.total_contracts_active) as perc_adoption
    from {{ ref('stg_deel_hr__usage') }} as hr
        left join int_organization_contracts_monthly as oa
            on
                hr.organization_id = oa.organization_id
                and oa.reporting_month::date = date_trunc('month', hr.snapshot_date)
    where hr.snapshot_date < current_date
    qualify row_number() over (partition by hr.organization_id, crediting_month order by hr.snapshot_date desc) = 1
),

hris_crediting as ( -- Gets the crediting value for HRIS per organization based on number of active employees
    select
        {{ dbt_utils.generate_surrogate_key(['hu.organization_id', 'cv.crediting_value_rule', 'hu.crediting_month']) }} as uid,
        hu.organization_id,
        null as contract_id,
        cv.contract_category,
        cv.comparison_revenue_stream_id,
        -1 as revenue_stream_id,
        cv.crediting_value_rule,
        hu.reporting_date as crediting_date,
        iff(
            hu.active_count < coalesce(lag(hu.active_count, 1) over (partition by hu.organization_id order by hu.crediting_month), 0),
            0,
            hu.active_count - coalesce(lag(hu.active_count, 1) over (partition by hu.organization_id order by hu.crediting_month), 0)
        ) * 5 as crediting_mrr
    from hris_usage as hu

        left join crediting_seed as cv
            on cv.revenue_stream_id = -1
    where hu.perc_adoption >= 0.5
    qualify crediting_mrr > 0
),

final as (
    select
        imc.uid,
        imc.organization_id,
        imc.contract_id,
        imc.contract_id::string as contract_id_str,-- added to allow for deel it string contract ids and not disrupt the daily snapshot
        imc.contract_category,
        imc.revenue_stream_id,
        imc.crediting_value_rule,
        imc.crediting_date::date as crediting_date,
        imc.crediting_mrr
    from incremental_mrr_crediting as imc
    where
        imc.crediting_date >= '2024-12-01'

    union all

    select
        hc.uid,
        hc.organization_id,
        hc.contract_id,
        hc.contract_id::string as contract_id_str,-- added to allow for deel it string contract ids and not disrupt the daily snapshot
        hc.contract_category,
        hc.revenue_stream_id,
        hc.crediting_value_rule,
        hc.crediting_date::date as crediting_date,
        hc.crediting_mrr
    from hris_crediting as hc
    where hc.crediting_date >= '2024-12-01'

)

select * from final
