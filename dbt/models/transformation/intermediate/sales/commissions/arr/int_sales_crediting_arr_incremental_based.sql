-- int_sales_crediting_arr_incremental_based.sql
-- used for peo, engage, usp, shield payg, gp, hris
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with monthly_revenue as (
    select
        rb.organization_id,
        rb.contract_id::int as contract_id,
        rb.revenue_stream_id,
        date_trunc(month, rb.sales_revenue_date) as mrr_month,
        min(rb.sales_revenue_date) as first_monthly_sales_rev_date,
        -- gp looks at the largest fee payment per month
        max(
            case
                when rb.revenue_stream_id = '36' then rb.revenue_in_usd
                when rb.revenue_stream_id = '46' then (rb.revenue_in_usd * 2) --invoiced 2x per month
            end
        ) as max_monthly_revenue_in_usd,
        -- peo uses the sum of revenue amount per month whilst the others use sum of invoice amount
        sum(case when rb.revenue_stream_id in ('5', '73') then rb.revenue_in_usd else rb.invoice_amount_usd end) as monthly_revenue_in_usd
    from {{ ref('fact_revenues_base') }} as rb

        left join {{ ref('int_sales_crediting_arr_contracts') }} as c
            on rb.contract_id = c.contract_id

    where
        rb.revenue_stream_id in (5, 73, 115, 63, 36, 46)
        and (c.contract_type_group is null or c.contract_type_group != 'fixed')
        and rb.sales_revenue_date is not null

    group by all
),

incremental_mrr as ( -- Gets the incremental MRR upon each payment in reference to the MRR month
    select
        *,
        coalesce(max_monthly_revenue_in_usd, monthly_revenue_in_usd) as monthly_revenue_usd,
        coalesce(
            max(monthly_revenue_usd)
                over (
                    partition by organization_id, contract_id, revenue_stream_id
                    order by mrr_month rows between unbounded preceding and 1 preceding
                ), 0
        )
            as credited_mrr_to_date,
        iff(monthly_revenue_usd > credited_mrr_to_date, monthly_revenue_usd - credited_mrr_to_date, 0) as incremental_mrr
    from monthly_revenue
),

incremental_mrr_crediting as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'im.organization_id', 'im.contract_id', 'cv.crediting_value_rule', 'im.first_monthly_sales_rev_date', 'im.mrr_month']) }}
            as uid,
        im.organization_id,
        im.contract_id,
        cv.contract_category,
        im.revenue_stream_id,
        cv.crediting_value_rule,
        im.first_monthly_sales_rev_date as crediting_date,
        im.incremental_mrr as crediting_mrr
    from incremental_mrr as im

        left join {{ ref('crediting_value_rev_streams') }} as cv
            on im.revenue_stream_id = cv.revenue_stream_id
    where
        crediting_mrr > 0
        and cv.crediting_value_rule != 'shield_fixed'  --both shield_payg and fixed have the same rev_stream_id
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
        date_trunc('month', hr.reporting_date) as crediting_month,
        hr.organization_id,
        hr.reporting_date,
        hr.active_count,
        hr.total_workforce,
        div0(hr.active_count, oa.total_contracts_active) as perc_adoption
    from {{ ref('int_organization_deelhr_daily') }} as hr
        left join int_organization_contracts_monthly as oa
            on
                hr.organization_id = oa.organization_id
                and oa.reporting_month::date = date_trunc('month', hr.reporting_date)
    qualify row_number() over (partition by hr.organization_id, crediting_month order by hr.reporting_date desc) = 1
),

hris_crediting as ( -- Gets the crediting value for HRIS per organization based on number of active employees
    select
        {{ dbt_utils.generate_surrogate_key(['hu.organization_id', 'cv.crediting_value_rule', 'hu.crediting_month']) }} as uid,
        hu.organization_id,
        null as contract_id,
        cv.contract_category,
        -1 as revenue_stream_id,
        cv.crediting_value_rule,
        hu.reporting_date as crediting_date,
        iff(
            hu.active_count < coalesce(lag(hu.active_count, 1) over (partition by hu.organization_id order by hu.crediting_month), 0),
            0,
            hu.active_count - coalesce(lag(hu.active_count, 1) over (partition by hu.organization_id order by hu.crediting_month), 0)
        ) * 5 as crediting_mrr
    from hris_usage as hu

        left join {{ ref('crediting_value_rev_streams') }} as cv
            on cv.revenue_stream_id = -1
    where hu.perc_adoption >= 0.5
    qualify crediting_mrr > 0
),

final as (
    select
        imc.uid,
        imc.organization_id,
        imc.contract_id,
        imc.contract_category,
        imc.revenue_stream_id,
        imc.crediting_value_rule,
        imc.crediting_date,
        imc.crediting_mrr
    from incremental_mrr_crediting as imc
    where
        imc.crediting_date >= '2024-06-01'

    union all

    select
        hc.uid,
        hc.organization_id,
        hc.contract_id,
        hc.contract_category,
        hc.revenue_stream_id,
        hc.crediting_value_rule,
        hc.crediting_date,
        hc.crediting_mrr
    from hris_crediting as hc
    where hc.crediting_date >= '2024-06-01'

)

select * from final
