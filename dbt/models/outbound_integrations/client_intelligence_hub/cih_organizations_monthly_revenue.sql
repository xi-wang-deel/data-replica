-- cih_organizations_monthly_revenue.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with final as (
    select
        reporting_month,
        organization_id,
        nullif(round(sum(committed_recurring_revenue)), 0) as committed_recurring_revenue,
        nullif(round(sum(net_realized_recurring_commitment)), 0) as net_realized_recurring_commitment,
        nullif(round(sum(actual_recurring_revenue)), 0) as actual_recurring_revenue
    from {{ ref('rpt_order_form_revenue_comparison_monthly') }}
    where reporting_month between current_date - interval '6 months' and current_date + interval '12 months'
    group by reporting_month, organization_id
)

select
    {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
    *
from final
order by organization_id
