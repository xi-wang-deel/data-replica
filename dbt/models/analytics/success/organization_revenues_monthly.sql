{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'organization_revenue_monthly_id',
    tags = ['hourly', 'success']
) }}

-- Description: ORGANIZATION level aggregate for revenue
-- This table aggregates from the client table to avoid duplicating the self join logic.
-- The monthly comparison and running total calculation are the two sections recalculated after transformations.

with monthly_org_base as ( -- aggregate client table for main data points
    select
        month_date,
        organization_id,
        sum(revenue_in_usd) as revenue_in_usd,
        sum(previous_revenue_in_usd) as previous_revenue_in_usd,
        sum(saas_revenue_in_usd) as saas_revenue_in_usd,
        sum(previous_saas_revenue_in_usd) as previous_saas_revenue_in_usd,
        sum(eor_revenue_in_usd) as eor_revenue_in_usd,
        sum(previous_eor_revenue_in_usd) as previous_eor_revenue_in_usd,
        sum(contractor_revenue_in_usd) as contractor_revenue_in_usd,
        sum(previous_contractor_revenue_in_usd) as previous_contractor_revenue_in_usd,
        sum(shield_revenue_in_usd) as shield_revenue_in_usd,
        sum(previous_shield_revenue_in_usd) as previous_shield_revenue_in_usd,
        sum(other_revenue_in_usd) as other_revenue_in_usd,
        sum(previous_other_revenue_in_usd) as previous_other_revenue_in_usd
    from {{ ref('client_revenues_monthly') }}
    group by 1, 2
),

max_month_per_org as ( -- grab first record per organization
    select
        organization_id,
        max(month_date) as max_month_date
    from monthly_org_base
    group by 1
)

select
    {{ dbt_utils.surrogate_key(['mob.month_date', 'mob.organization_id']) }} as organization_revenue_monthly_id,
    mob.month_date,
    mob.organization_id,
    mob.month_date = mmpo.max_month_date as is_latest_month,
    mob.revenue_in_usd,
    mob.previous_revenue_in_usd,
    mob.saas_revenue_in_usd,
    mob.previous_saas_revenue_in_usd,
    mob.eor_revenue_in_usd,
    mob.previous_eor_revenue_in_usd,
    mob.contractor_revenue_in_usd,
    mob.previous_contractor_revenue_in_usd,
    mob.shield_revenue_in_usd,
    mob.previous_shield_revenue_in_usd,
    mob.other_revenue_in_usd,
    mob.previous_other_revenue_in_usd,

    -- comparisons for monthly pct change - utilize rounded values to 2 decimals
    round(coalesce(coalesce(round(mob.saas_revenue_in_usd, 2), 0) - round(mob.previous_saas_revenue_in_usd, 2), 0) / nullif(round(mob.previous_saas_revenue_in_usd, 2), 0), 2) as latest_saas_revenue_change,
    round(coalesce(coalesce(round(mob.revenue_in_usd, 2), 0) - round(mob.previous_revenue_in_usd, 2), 0) / nullif(round(mob.previous_revenue_in_usd, 2), 0), 2) as latest_revenue_change,

    -- running sum revenues
    sum(coalesce(mob.revenue_in_usd,0)) over (partition by mob.organization_id order by mob.month_date) as total_revenue_in_usd,
    sum(coalesce(mob.saas_revenue_in_usd,0)) over (partition by mob.organization_id order by mob.month_date) as total_saas_revenue_in_usd,
    sum(coalesce(mob.eor_revenue_in_usd,0)) over (partition by mob.organization_id order by mob.month_date) as total_eor_revenue_in_usd,
    sum(coalesce(mob.contractor_revenue_in_usd,0)) over (partition by mob.organization_id order by mob.month_date) as total_contractor_revenue_in_usd,
    sum(coalesce(mob.shield_revenue_in_usd,0)) over (partition by mob.organization_id order by mob.month_date) as total_shield_revenue_in_usd,
    sum(coalesce(mob.other_revenue_in_usd,0)) over (partition by mob.organization_id order by mob.month_date) as total_other_revenue_in_usd

from monthly_org_base mob
    left join max_month_per_org mmpo
        on mmpo.organization_id = mob.organization_id