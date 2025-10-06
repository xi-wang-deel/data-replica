-- int_order_form_product_realization_monthly
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with committed_monthly as (
    select
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id_fixed,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit_fixed,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code_fixed,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id_fixed',
            'business_unit_fixed', 'primary_product_code_fixed']) }}
            as unique_key,
        reporting_month,
        sum(committed_revenue_usd) as committed_revenue_usd,
        sum(committed_recurring_revenue_usd) as committed_recurring_revenue_usd,
        sum(committed_one_time_revenue_usd) as committed_one_time_revenue_usd,
        sum(committed_primary_recurring_quantity) as committed_primary_recurring_quantity
    from {{ ref('int_order_form_products_monthly') }}
    where is_valid_order_form_today
    group by all
),

revenue_monthly as (
    select
        unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        revenue_usd,
        recurring_revenue_usd,
        unrealized_commitment_revenue_usd
    from {{ ref('int_organization_revenue_monthly') }}
),

spine as (
    select
        unique_key,
        reporting_month,
        organization_id_fixed as organization_id,
        business_unit_fixed as business_unit,
        primary_product_code_fixed as primary_product_code
    from committed_monthly
    union distinct
    select
        unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code
    from revenue_monthly
),

combined as (
    select
        spine.*,

        coalesce(c.committed_revenue_usd, 0) as committed_revenue_usd,
        coalesce(c.committed_recurring_revenue_usd, 0) as committed_recurring_revenue_usd,
        coalesce(c.committed_one_time_revenue_usd, 0) as committed_one_time_revenue_usd,
        coalesce(c.committed_primary_recurring_quantity, 0) as committed_primary_recurring_quantity,

        coalesce(r.revenue_usd, 0) as revenue_usd,
        coalesce(r.recurring_revenue_usd, 0) as recurring_revenue_usd,
        coalesce(r.unrealized_commitment_revenue_usd, 0) as unrealized_commitment_revenue_usd

    from spine
        left join committed_monthly as c
            on spine.unique_key = c.unique_key
        left join revenue_monthly as r
            on spine.unique_key = r.unique_key
),

add_realization as (
    select
        *,

        -- only make a comparison if there is a commitment and primary product
        committed_revenue_usd > 0 and primary_product_code != 'no_primary_product_attributed' as has_realization_comparison,

        -- two versions of realization: revenue and recurring revenue
        iff(has_realization_comparison, revenue_usd, 0) as net_realized_commitment_usd,
        least(committed_revenue_usd, net_realized_commitment_usd)
            as gross_realized_commitment_usd,
        greatest(committed_revenue_usd - net_realized_commitment_usd, 0)
            as under_realized_commitment_usd,
        greatest(net_realized_commitment_usd - committed_revenue_usd, 0)
            as over_realized_commitment_usd,

        committed_recurring_revenue_usd > 0 and primary_product_code != 'no_primary_product_attributed' as has_recurring_realization_comparison,
        iff(has_recurring_realization_comparison, recurring_revenue_usd, 0) as net_realized_recurring_commitment_usd,
        least(committed_recurring_revenue_usd, net_realized_recurring_commitment_usd)
            as gross_realized_recurring_commitment_usd,
        greatest(committed_recurring_revenue_usd - net_realized_recurring_commitment_usd, 0)
            as under_realized_recurring_commitment_usd,
        greatest(net_realized_recurring_commitment_usd - committed_recurring_revenue_usd, 0)
            as over_realized_recurring_commitment_usd

    from combined
),

final as (
    select
        b.*,

        -- activatable: recurring only

        -- determines which month of recurring revenues to compare to
        case
            when b.committed_recurring_revenue_usd = 0 then null
            when b.reporting_month < date_trunc(month, current_date) then b.reporting_month -- for past months, use the same past month
            else date_trunc(month, current_date) - interval '1 month' -- for future months, use most recent completed month
        end as activated_comparison_month,

        coalesce(cmp_month.recurring_revenue_usd - cmp_month.unrealized_commitment_revenue_usd, 0) as net_activated_recurring_revenue_usd,
        least(b.committed_recurring_revenue_usd, net_activated_recurring_revenue_usd) as gross_activated_recurring_revenue_usd,
        b.committed_recurring_revenue_usd - gross_activated_recurring_revenue_usd as activatable_recurring_revenue_usd

    from add_realization as b
        left join combined as cmp_month
            on
                activated_comparison_month = cmp_month.reporting_month
                and b.organization_id = cmp_month.organization_id
                and b.business_unit = cmp_month.business_unit
                and b.primary_product_code = cmp_month.primary_product_code
)

select * from final
