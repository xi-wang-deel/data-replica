-- int_order_form_product_won_monthly
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with line_items as (
    select
        * exclude (organization_id),
        date_trunc(month, signed_date)::date as reporting_month, -- TODO: change to opportunity_won_date
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id,
        min(line_item_start_month) over (partition by opportunity_id, primary_product_code) as min_line_item_start_month,
        max(line_item_end_month) over (partition by opportunity_id, primary_product_code) as max_line_item_end_month,
        datediff(month, min_line_item_start_month, max_line_item_end_month) + 1 as order_form_product_duration_months
    from {{ ref('int_order_form_line_items') }}
    where is_valid_order_form_today

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id',
        'business_unit', 'primary_product_code']) }} as unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,

        sum(committed_revenue_usd) as total_tcv,
        sum(committed_recurring_revenue_usd / (order_form_product_duration_months / 12)) as total_acv,
        sum(committed_annual_run_rate_usd) as total_annual_run_rate_usd,

        sum(case when is_renewal = false then committed_revenue_usd end) as new_commit_tcv,
        sum(case when is_renewal = false then committed_recurring_revenue_usd / (order_form_product_duration_months / 12) end) as new_commit_acv,
        sum(case when is_renewal = false then committed_annual_run_rate_usd end) as new_commit_annual_run_rate_usd,

        sum(case when is_renewal = true then committed_revenue_usd end) as renewal_tcv,
        sum(case when is_renewal = true then committed_recurring_revenue_usd / (order_form_product_duration_months / 12) end) as renewal_acv,
        sum(case when is_renewal = true then committed_annual_run_rate_usd end) as renewal_annual_run_rate_usd

    from line_items
    group by all
)

select * from final
