-- int_order_form_won_monthly
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with monthly as (
    select
        date_trunc(month, signed_date)::date as reporting_month,
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id,

        sum(committed_recurring_revenue_usd / (order_form_duration_months / 12)) as total_acv,
        sum(case when is_renewal = false then committed_recurring_revenue_usd / (order_form_duration_months / 12) end) as new_commit_acv,
        sum(case when is_renewal = true then committed_recurring_revenue_usd / (order_form_duration_months / 12) end) as renewal_acv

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
