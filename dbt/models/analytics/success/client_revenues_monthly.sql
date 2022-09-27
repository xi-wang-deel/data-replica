{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'client_revenue_monthly_id',
    tags = ['hourly', 'success']
) }}

-- Description: CLIENT level aggregate for revenue
-- This table NEEDS to include a row for a month that an existing organization reports 0 revenue.
-- This is to compare monthly revenue changes and report on instances in which revenue drops 100%.

with main_base as ( -- main table storing the logic to group revenues
    select
        date_trunc(month, fr.sales_revenue_date) as month_date,
        fr.profile_id,
        fr.organization_id,
        sum(fr.revenue_in_usd) as revenue_in_usd,
        sum(iff(rs.is_saas = true, fr.revenue_in_usd, 0)) as saas_revenue_in_usd,
        sum(iff(rs.revenue_category = 'EOR', fr.revenue_in_usd, 0)) as eor_revenue_in_usd,
        sum(iff(rs.revenue_category = 'Contractor fees', fr.revenue_in_usd, 0)) as contractor_revenue_in_usd,
        sum(iff(rs.revenue_category = 'Deel shield', fr.revenue_in_usd, 0)) as shield_revenue_in_usd,
        sum(iff(rs.revenue_category not in ('EOR', 'Contractor fees', 'Deel shield'), fr.revenue_in_usd, 0)) as other_revenue_in_usd
    from {{ ref('fact_revenues') }} fr
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    where (fr.profile_id is not null
        or fr.organization_id is not null)
    group by 1, 2, 3
),

base_with_future_month as ( -- join to self and create artificial future month
    select
        prev.month_date + interval '1 Month' as month_date,
        prev.organization_id,
        prev.profile_id,
        curr.revenue_in_usd,
        prev.revenue_in_usd as previous_revenue_in_usd,
        curr.saas_revenue_in_usd,
        prev.saas_revenue_in_usd as previous_saas_revenue_in_usd,
        curr.eor_revenue_in_usd,
        prev.eor_revenue_in_usd as previous_eor_revenue_in_usd,
        curr.contractor_revenue_in_usd,
        prev.contractor_revenue_in_usd as previous_contractor_revenue_in_usd,
        curr.shield_revenue_in_usd,
        prev.shield_revenue_in_usd as previous_shield_revenue_in_usd,
        curr.other_revenue_in_usd,
        prev.other_revenue_in_usd as previous_other_revenue_in_usd
    from
        main_base prev
        left join main_base curr
            on curr.month_date = prev.month_date + interval '1 Month'
            and ifnull(curr.organization_id,0) = ifnull(prev.organization_id,0)
            and ifnull(curr.profile_id,0) = ifnull(prev.profile_id,0)
),

base_first_month as ( -- create table storing first record per org
    select
        curr.month_date,
        curr.organization_id,
        curr.profile_id,
        curr.revenue_in_usd,
        curr.saas_revenue_in_usd,
        curr.eor_revenue_in_usd,
        curr.contractor_revenue_in_usd,
        curr.shield_revenue_in_usd,
        curr.other_revenue_in_usd
    from
        main_base curr
        left join main_base prev
            on prev.month_date = curr.month_date - interval '1 month'
            and ifnull(prev.organization_id,0) = ifnull(curr.organization_id,0)
            and ifnull(prev.profile_id,0) = ifnull(curr.profile_id,0)
    where
        prev.organization_id is null
        and prev.profile_id is null
),

merged_base as ( -- create union for data with future month, and first month per org
    select
        month_date,
        profile_id,
        organization_id,
        revenue_in_usd,
        previous_revenue_in_usd,
        saas_revenue_in_usd,
        previous_saas_revenue_in_usd,
        eor_revenue_in_usd,
        previous_eor_revenue_in_usd,
        contractor_revenue_in_usd,
        previous_contractor_revenue_in_usd,
        shield_revenue_in_usd,
        previous_shield_revenue_in_usd,
        other_revenue_in_usd,
        previous_other_revenue_in_usd
    from base_with_future_month
    where month_date <= date_trunc(month, current_date) -- remove future dates

    union all

    select
        month_date,
        profile_id,
        organization_id,
        revenue_in_usd,
        null as previous_revenue_in_usd,
        saas_revenue_in_usd,
        null as previous_saas_revenue_in_usd,
        eor_revenue_in_usd,
        null as previous_eor_revenue_in_usd,
        contractor_revenue_in_usd,
        null as previous_contractor_revenue_in_usd,
        shield_revenue_in_usd,
        null as previous_shield_revenue_in_usd,
        other_revenue_in_usd,
        null as previous_other_revenue_in_usd
    from base_first_month
),

max_month_per_profile as ( -- graph first month per profile and org
    select
        profile_id,
        organization_id,
        max(month_date) as max_month_date
    from merged_base
    group by 1, 2
)


select
    {{ dbt_utils.surrogate_key(['mb.month_date', 'mb.profile_id', 'mb.organization_id']) }} as client_revenue_monthly_id,
    mb.month_date,
    mb.organization_id,
    mb.profile_id,
    mb.month_date = mmpp.max_month_date as is_latest_month,
    coalesce(mb.revenue_in_usd, 0) as revenue_in_usd,
    mb.previous_revenue_in_usd,
    coalesce(mb.saas_revenue_in_usd, 0) as saas_revenue_in_usd,
    mb.previous_saas_revenue_in_usd,
    coalesce(mb.eor_revenue_in_usd, 0) as eor_revenue_in_usd,
    mb.previous_eor_revenue_in_usd,
    coalesce(mb.contractor_revenue_in_usd, 0) as contractor_revenue_in_usd,
    mb.previous_contractor_revenue_in_usd,
    coalesce(mb.shield_revenue_in_usd, 0) as shield_revenue_in_usd,
    mb.previous_shield_revenue_in_usd,
    coalesce(mb.other_revenue_in_usd, 0) as other_revenue_in_usd,
    mb.previous_other_revenue_in_usd,

    -- comparisons for monthly pct change - utilize rounded values to 2 decimals
    round(coalesce(coalesce(round(saas_revenue_in_usd, 2), 0) - round(mb.previous_saas_revenue_in_usd, 2), 0) / nullif(round(mb.previous_saas_revenue_in_usd, 2),0),2) as latest_saas_revenue_change,
    round(coalesce(coalesce(round(revenue_in_usd, 2), 0) - round(mb.previous_revenue_in_usd, 2), 0) / nullif(round(mb.previous_revenue_in_usd, 2),0),2) as latest_revenue_change,

    -- running sum revenues
    sum(coalesce(revenue_in_usd,0)) over (partition by mb.profile_id, mb.organization_id order by mb.month_date) as total_revenue_in_usd,
    sum(coalesce(saas_revenue_in_usd,0)) over (partition by mb.profile_id, mb.organization_id order by mb.month_date) as total_saas_revenue_in_usd,
    sum(coalesce(eor_revenue_in_usd,0)) over (partition by mb.profile_id, mb.organization_id order by mb.month_date) as total_eor_revenue_in_usd,
    sum(coalesce(contractor_revenue_in_usd,0)) over (partition by mb.profile_id, mb.organization_id order by mb.month_date) as total_contractor_revenue_in_usd,
    sum(coalesce(shield_revenue_in_usd,0)) over (partition by mb.profile_id, mb.organization_id order by mb.month_date) as total_shield_revenue_in_usd,
    sum(coalesce(other_revenue_in_usd,0)) over (partition by mb.profile_id, mb.organization_id order by mb.month_date) as total_other_revenue_in_usd

from merged_base mb
    left join max_month_per_profile mmpp
        on mmpp.profile_id = mb.profile_id
        and mmpp.organization_id = mb.organization_id