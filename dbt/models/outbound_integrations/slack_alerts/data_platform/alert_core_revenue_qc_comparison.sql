-- alert_core_revenue_qc_comparison.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with incremental_metrics as (
    select
        opm.business_unit,
        opm.reporting_month,
        opm.business_unit || opm.reporting_month as unique_key,
        round(sum(opm.revenue_usd), 0) as rev_analytics,
        round(sum(opm.existing_business_revenue_usd), 0) as existing_business_rev_analytics
    from {{ ref('fact_organization_product_monthly') }} as opm
    -- exclude organizations that are deleted cf https://docs.google.com/document/d/10zVCW5gA9XNgvWIYZ1Yxt7N2OWSOWd6KXBkPyLFkdX4/edit?tab=t.0
        inner join {{ ref('base_organization') }} as o on opm.organization_id::varchar = o.organization_id::varchar
    group by all
),

source_metrics as (
    select
        orm.business_unit,
        orm.reporting_month,
        orm.business_unit || orm.reporting_month as unique_key,
        round(sum(orm.revenue_usd), 0) as rev_intermediate,
        round(sum(orm.existing_business_revenue_usd), 0) as existing_business_rev_intermediate
    from
        {{ ref('int_organization_revenue_monthly') }} as orm
        -- exclude organizations that are deleted cf https://docs.google.com/document/d/10zVCW5gA9XNgvWIYZ1Yxt7N2OWSOWd6KXBkPyLFkdX4/edit?tab=t.0
        inner join {{ ref('base_organization') }} as o on orm.organization_id::varchar = o.organization_id::varchar
    group by all
),

final as (
    select
        coalesce(sm.business_unit, im.business_unit) as business_unit,
        coalesce(sm.reporting_month, im.reporting_month) as date,
        coalesce(sm.rev_intermediate, 0) as intermediate_revenue,
        coalesce(im.rev_analytics, 0) as analytics_revenue,
        intermediate_revenue - analytics_revenue as diff_rev,
        coalesce(sm.existing_business_rev_intermediate, 0) as existing_business_rev_intermediate,
        coalesce(im.existing_business_rev_analytics, 0) as existing_business_rev_analytics,
        existing_business_rev_intermediate - existing_business_rev_analytics as diff_existent_business

    from
        source_metrics as sm
        full outer join incremental_metrics as im
            on sm.unique_key = im.unique_key
)

select *
from final
where
    (abs(diff_rev) > 10000 or abs(diff_existent_business) > 10000)
    -- snooze alert until we apply the new business units (start of Q2à
    and current_date > '2025-04-03'
order by abs(diff_rev) desc, abs(diff_existent_business) desc
