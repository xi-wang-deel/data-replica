-- rpt_order_form_revenue_comparison_monthly

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    tags = ['hourly']
) }}

with of_line_items_monthly as (
    select * from {{ ref('rpt_order_form_line_items_monthly') }}
),

of_primary_products_rollup as (
    -- granularity switched to primary product code
    select
        reporting_month,
        organization_id,
        organization_name,
        primary_product_code,
        sum(committed_monthly_recurring_revenue) as committed_monthly_recurring_revenue,
        sum(committed_one_time_revenue) as committed_one_time_revenue,
        sum(committed_revenue) as committed_revenue,
        sum(committed_primary_recurring_quantity) as committed_primary_recurring_quantity
    from of_line_items_monthly
    group by all
),

of_primary_products_monthly as (
    select
        *,
        -- window function on number of other primary product line items this month
        -- will be used downstream
        count(*) over (partition by reporting_month, organization_id) as count_primary_products_this_month
    from of_primary_products_rollup
),

/*=============================================REVENUE COMPARISON============================================*/
revenues_primary_products_monthly as (
    -- revenues per org and primary product
    select
        date_trunc(month, fr.revenue_date) as revenue_month,
        fr.organization_id,
        rs.primary_product_code,
        sum(fr.revenue_in_usd) as total_revenue
    from analytics.dbt_revenue.fact_revenues as fr
        left join analytics.dbt_revenue.dim_revenue_stream as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
    where rs.primary_product_code is not null
    group by all
),

revenues_monthly as (
    -- revenues from primary product, but without the product grain
    -- used for OFs with missing revenues
    select
        revenue_month,
        organization_id,
        sum(total_revenue) as total_revenue
    from revenues_primary_products_monthly
    group by all
),

final as (
    select
        ppm.*,
        case
            when (
                ppm.primary_product_code not in ('other')
                or (
                    ppm.primary_product_code = 'missing_product'
                    and ppm.count_primary_products_this_month = 1
                )
            )
                then coalesce(rppm.total_revenue, missing_rm.total_revenue, 0)
        end as net_realized_commitment,
        least(ppm.committed_revenue, net_realized_commitment) as gross_realized_commitment,
        greatest(ppm.committed_revenue - net_realized_commitment, 0) as under_realized_commitment,
        greatest(net_realized_commitment - ppm.committed_revenue, 0) as over_realized_commitment,
        case when net_realized_commitment is null then ppm.committed_revenue end as committed_no_comparison

    from of_primary_products_monthly as ppm
        left join revenues_primary_products_monthly as rppm
            on
                ppm.reporting_month = rppm.revenue_month
                and ppm.organization_id = rppm.organization_id
                and ppm.primary_product_code = rppm.primary_product_code
        left join revenues_monthly as missing_rm
            on
                -- only join to missing_product if the org has no other primary products that month
                ppm.reporting_month = missing_rm.revenue_month
                and ppm.organization_id = missing_rm.organization_id
                and ppm.primary_product_code = 'missing_product'
                and ppm.count_primary_products_this_month = 1
    group by all
)

select *
from final
