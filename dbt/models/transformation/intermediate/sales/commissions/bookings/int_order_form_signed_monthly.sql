-- int_order_form_signed_monthly
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with monthly as (
    select
        date_trunc(month, signed_date)::date as reporting_month,
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id,

        sum(committed_revenue_usd) as signed_order_forms_tcv,
        sum(committed_recurring_revenue_usd / (order_form_duration_months / 12)) as signed_order_forms_acv,
        sum(committed_annual_run_rate_usd) as signed_order_forms_annual_run_rate_usd

    from {{ ref('int_order_form_line_items') }}
    where is_valid_order_form_today
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
        *
    from monthly
)

select * from final
