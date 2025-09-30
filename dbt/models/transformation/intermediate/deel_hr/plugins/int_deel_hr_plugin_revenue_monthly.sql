-- int_deel_hr_plugin_revenue_monthly

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_hr',
    tags = ['daily', 'plugins']
  )
}}

with plugin_seat_usages as (
    select
        organization_id,
        invoice_id,
        package_type,
        date_trunc('month', period_end_date) as usage_month,
        total_seats,
        max_legacy_seats,
        max_platform_seats,
        min_seats as min_contracted_seats
    from {{ ref('stg_deel_public__plugin_seat_usages') }}
    where invoice_id is not null
),

revenues as (
    select
        organization_id,
        invoice_id,
        date_trunc('month', revenue_date) as revenue_month,
        sum(iff(new_revenue_stream = 'Deel Plugins', mrr_in_usd, null)) as total_revenue_deel_plugins_mrr_in_usd,
        sum(iff(new_revenue_stream = 'Deel Engage', mrr_in_usd, null)) as total_revenue_deel_engage_mrr_in_usd

    from {{ ref('fact_revenues_base') }}
    where new_revenue_stream in ('Deel Plugins', 'Deel Engage')
    group by 1, 2, 3
),

invoiced_engage_user_count as (
    select
        invoice_id,
        quantity
    from {{ ref('int_invoice_line_item') }}
    where type = 'ENGAGE_HR_SUITE_SUBSCRIPTION_FEE'
    qualify row_number() over (partition by invoice_id order by updated_at desc) = 1
),

joined as (

    select
        psu.organization_id,
        psu.invoice_id,
        r.revenue_month,
        psu.package_type,
        psu.total_seats,
        psu.max_legacy_seats,
        psu.max_platform_seats,
        psu.min_contracted_seats,
        ieuc.quantity as engage_bundle_invoiced_user_count,
        r.total_revenue_deel_plugins_mrr_in_usd,
        r.total_revenue_deel_engage_mrr_in_usd,
        iff(psu.package_type = 'ENGAGE_BUNDLE' and psu.total_seats > 0, true, false) as has_engage_and_plugins,
        iff(
            psu.package_type = 'ENGAGE_BUNDLE' and greatest(psu.max_legacy_seats, psu.max_platform_seats) > engage_bundle_invoiced_user_count,
            true,
            false
        )
            as has_more_active_plugin_than_engage_users

    from plugin_seat_usages as psu

        inner join revenues as r
            on psu.invoice_id = r.invoice_id
        left join invoiced_engage_user_count as ieuc
            on psu.invoice_id = ieuc.invoice_id

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'invoice_id', 'package_type']) }} as unique_key,
        *

    from joined
)

select * from final
