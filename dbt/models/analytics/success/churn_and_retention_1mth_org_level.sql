{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["hourly", "success"]
) }}

with main_data as (
    select
           date_trunc('month', fr.sales_revenue_date) as mth,
           fr.organization_id,
           sum(fr.revenue_in_usd) as revenue_in_usd
    from
        {{ ref('fact_revenues') }} fr
    where
        fr.revenue_in_usd > 0
        and fr.is_org_active_in_revenue_month = true
        --and to_char(revenue_date, 'YYYY-MM') in ('2019-04', '2019-05', '2019-06', '2019-07')
        --and organization_id in (8828, 10570, 4140, 6031, 11294, 12443)
        --and organization_id in ('4043','5896','8467','7015','7246','3755','4537','14719','13582','13526')
    group by 1, 2
    order by 1, 2
),

with_prev_activity as (
    select
        prev.mth + interval '1 month' as analysed_month,
        prev.organization_id,
        prev.revenue_in_usd as prev_revenue,
        curr.revenue_in_usd as current_revenue,
        case
           when curr.revenue_in_usd is null then 'Churn 1 mth'
           when curr.revenue_in_usd - prev.revenue_in_usd < -10 then 'Downsell'
           when curr.revenue_in_usd - prev.revenue_in_usd between -10 and 10 then 'Flat'
           when curr.revenue_in_usd - prev.revenue_in_usd > 10 then 'Upsell'
        end as activity_type,
        curr.revenue_in_usd - prev.revenue_in_usd as revenue_diff
    from
        main_data prev
        left join main_data curr
            on curr.mth = prev.mth + interval '1 month'
            and curr.organization_id = prev.organization_id

    union all

    select
        prev.mth + interval '2 month' as analysed_month,
        prev.organization_id,
        prev.revenue_in_usd as prev_revenue,
        curr.revenue_in_usd as current_revenue,
        case
           when curr.revenue_in_usd is null then 'Churn 2 mths'
        end as activity_type,
        curr.revenue_in_usd - prev.revenue_in_usd as revenue_diff
    from
        main_data prev
        left join main_data curr
            on curr.mth = prev.mth + interval '2 month'
            and curr.organization_id = prev.organization_id
    where
        curr.organization_id is null
    order by 1, 2
),

new_orgs as (
    select
        curr.mth,
        curr.organization_id,
        sum(curr.revenue_in_usd) as revenue_in_usd
    from
        main_data curr
        left join main_data prev
            on prev.mth = curr.mth - interval '1 month'
            and prev.organization_id = curr.organization_id
    where
        prev.organization_id is null
    group by 1, 2
),

final_q as (
    select
        analysed_month,
        organization_id,
        prev_revenue,
        current_revenue,
        activity_type,
        revenue_diff
    from with_prev_activity
    qualify row_number() over(partition by analysed_month, organization_id order by activity_type) = 1 -- if one org is duplicated it means it has churn 1 + 2 months, we should keep only 2mths
    union all
    select
        mth,
        organization_id,
        null as prev_revenue,
        revenue_in_usd,
        'New' as activity_type,
        revenue_in_usd
    from new_orgs
),

first_month_by_org as (
-- creates a row number for each record and filters for 1. This is the first row of a subscription - 'New'
-- store count of orgs and current revenue for later user
    select
        organization_id,
        analysed_month,
        analysed_month as subscription_start,
        count(distinct organization_id) as count_orgs,
        sum(current_revenue) as start_mrr
    from
        final_q
    --where organization_id in ('4043','5896','8467','7015','7246','3755','4537','14719','13582','13526') -- for testing cohort analysis
    group by 1,2,3
    qualify row_number() over(partition by organization_id order by analysed_month asc) = 1
)

select
    f.analysed_month,
    f.organization_id,
    f.activity_type,
    fmbo.subscription_start,
    datediff(month, fmbo.subscription_start, f.analysed_month) as month_since_start,

    -- 1 month churn & retention
    count(distinct case when f.activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth') then f.organization_id end) as orgs_at_the_beginning,
    count(distinct case when f.activity_type in ('Flat', 'Downsell', 'Upsell') then f.organization_id end) as retained_orgs,
    -1 * count(distinct case when f.activity_type = 'Churn 1 mth' then f.organization_id end) as churned_orgs,
    count(distinct case when f.activity_type = 'New' then f.organization_id end) as new_orgs,
    count(distinct case when f.activity_type = 'Upsell' then f.organization_id end) as upsell_orgs,
    -1 * count(distinct case when f.activity_type = 'Downsell' then f.organization_id end) as downsell_orgs,

    coalesce(sum(case when f.activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth') then coalesce(f.prev_revenue, 0) end), 0) as mrr_at_the_beginning,
    coalesce(sum(case when f.activity_type in ('Flat', 'Downsell', 'Upsell') then coalesce(f.prev_revenue, 0) end), 0) as retained_mrr,
    -1 * coalesce(sum(case when f.activity_type = 'Churn 1 mth' then coalesce(f.prev_revenue, 0) end), 0) as churned_mrr,
    coalesce(sum(case when f.activity_type = 'New' then coalesce(f.revenue_diff, 0) end), 0) as new_mrr,
    coalesce(sum(case when f.activity_type = 'Upsell' then f.revenue_diff end), 0) as upsell_mrr,
    coalesce(sum(case when f.activity_type = 'Downsell' then f.revenue_diff end), 0) as downsell_mrr,

    --current revenue field inorder to measure changes within each month
    coalesce(sum(case when f.activity_type in ('New', 'Flat', 'Downsell', 'Upsell') then coalesce(f.current_revenue, 0) end), 0) as current_revenue,
    -- count of currently active orgs - this does not count orgs with 2m churn
    count(distinct case when f.activity_type in ('New', 'Flat', 'Downsell', 'Upsell') then f.organization_id end) as active_org

from final_q f
    left join first_month_by_org fmbo
        on fmbo.organization_id = f.organization_id
where
      f.analysed_month not in (date_trunc('month', current_timestamp()) + interval '1 month', date_trunc('month', current_timestamp()) + interval '2 months')
group by 1, 2, 3, 4, 5
order by 1, 2, 3