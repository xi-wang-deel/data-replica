-- cih_organizations_monthly_revenue

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with revenues as (

    select
        reporting_month,
        try_to_numeric(organization_id) as organization_id,
        round(sum(saas_revenue_usd))::number as saas_revenue,
        round(sum(recurring_revenue_usd))::number as actual_recurring_revenue
    from {{ ref('int_organization_revenue_monthly') }}
    where
        reporting_month between date_trunc(month, current_date) - interval '6 months' and date_trunc(month, current_date) + interval '12 months'
        and organization_id != 'no_organization_attributed'
    group by all

),

order_form as (
    select
        reporting_month,
        try_to_numeric(organization_id) as organization_id,
        nullif(round(sum(committed_recurring_revenue_usd)), 0)::number as committed_recurring_revenue,
        nullif(round(sum(net_realized_recurring_commitment_usd)), 0)::number as net_realized_recurring_commitment
    from {{ ref('int_order_form_product_realization_monthly') }}
    where
        reporting_month between current_date - interval '6 months' and current_date + interval '12 months'
        and organization_id != 'no_organization_attributed'
    group by reporting_month, organization_id
),

final as (
    select
        r.*,
        o.committed_recurring_revenue,
        o.net_realized_recurring_commitment
    from revenues as r
        left join order_form as o
            on
                r.reporting_month = o.reporting_month
                and r.organization_id = o.organization_id
)

select
    {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
    *
from final
order by organization_id
