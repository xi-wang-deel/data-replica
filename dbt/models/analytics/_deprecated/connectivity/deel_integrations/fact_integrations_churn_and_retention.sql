{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with eom_integration_activity as (
    select
        *,
        date_trunc('month', date) as month
    from {{ ref('fact_integrations_activity') }}
    where is_month_last_day_or_now = true
    -- todo: exclude churned org
),

final as (
    select distinct
        prev.month + interval '1 month' as analyzed_month,
        prev.organization_id,
        min(date_trunc('month', prev.created_at)) over (partition by prev.organization_id, prev.type) as first_integrated_at,
        prev.type,
        iff(curr.type is null, true, false) as is_churned_analyzed_month
    from eom_integration_activity as prev
        left join eom_integration_activity as curr
            on
                prev.month = curr.month - interval '1 month'
                and prev.organization_id = curr.organization_id
                and prev.type = curr.type
)

select *
from final
