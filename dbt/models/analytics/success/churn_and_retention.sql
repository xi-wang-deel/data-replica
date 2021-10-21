{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["revenue"]
) }}

with main_data as (
    select
           date_trunc('month', revenue_date) mth,
           organization_id,
           --revenue_stream_id, -- TODO to be added later
           sum(revenue_in_usd) revenue_in_usd
    from {{ref('fact_revenues')}}
    where
        revenue_in_usd > 0
        --and to_char(revenue_date, 'YYYY-MM') in ('2019-04', '2019-05', '2019-06')
        --and organization_id in (8828, 10570, 4140, 6031, 11294, 12443)
    group by 1, 2
    order by 1, 2
),

with_prev_activity as (
    select
        prev.mth + interval '1 month' analysed_month,
        prev.organization_id,
        prev.revenue_in_usd prev_revenue,
        curr.revenue_in_usd current_revenue,
       case
           when curr.revenue_in_usd is null then 'Churn'
           when curr.revenue_in_usd = prev.revenue_in_usd then 'Flat'
           when curr.revenue_in_usd < prev.revenue_in_usd then 'Downsell'
           when curr.revenue_in_usd > prev.revenue_in_usd then 'Upsell'
       end as activity_type,
       curr.revenue_in_usd - prev.revenue_in_usd as revenue_diff
    from main_data prev
        left join main_data curr
            on curr.mth = prev.mth + interval '1 month'
            and curr.organization_id = prev.organization_id
    order by 1, 2, 3
),

new_orgs as (
    select
        curr.mth,
        curr.organization_id,
        sum(curr.revenue_in_usd) revenue_in_usd
    from main_data curr
        left join main_data prev
            on prev.mth = curr.mth - interval '1 month'
            and prev.organization_id = curr.organization_id
    where
        prev.organization_id is null
    group by 1,2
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
    union all
    select
        mth,
        organization_id,
        null,
        revenue_in_usd,
        'New',
        revenue_in_usd
    from new_orgs
)

select
    analysed_month,
    organization_id,
    activity_type,
    count(distinct case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn') then ORGANIZATION_ID end) orgs_at_the_beginning,
    count(distinct case when activity_type in ('Flat', 'Downsell', 'Upsell') then ORGANIZATION_ID end) ratained_orgs,
    -1 * count(distinct case when activity_type = 'Churn' then ORGANIZATION_ID end) churned_orgs,
    count(distinct case when activity_type = 'New' then ORGANIZATION_ID end) new_orgs,
    count(distinct case when activity_type = 'Upsell' then ORGANIZATION_ID end) upsell_orgs,
    -1 * count(distinct case when activity_type = 'Downsell' then ORGANIZATION_ID end) downsell_orgs,

    coalesce(sum(case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn') then coalesce(prev_revenue, 0) end), 0) mrr_at_the_beginning,
    coalesce(sum(case when activity_type in ('Flat', 'Downsell', 'Upsell') then coalesce(prev_revenue, 0) end), 0) retained_mrr,
    -1 * coalesce(sum(case when activity_type = 'Churn' then coalesce(prev_revenue, 0) end), 0) churned_mrr,
    coalesce(sum(case when activity_type = 'New' then coalesce(revenue_diff, 0) end), 0) new_mrr,
    coalesce(sum(case when activity_type = 'Upsell' then revenue_diff end), 0) upsell_mrr,
    coalesce(sum(case when activity_type = 'Downsell' then revenue_diff end), 0) downsell_mrr

from final_q
where
      analysed_month not in (date_trunc('month', current_timestamp()) + interval '1 month')
group by 1,2,3
order by 1,2