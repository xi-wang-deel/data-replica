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
           dr.bod_revenue_category as product_type,
           sum(fr.revenue_in_usd) as revenue_in_usd
    from
        {{ ref('fact_revenues') }} fr
        join {{ ref('dim_revenue_stream') }} dr
            on dr.revenue_stream_id = fr.revenue_stream_id
    where
        fr.revenue_in_usd > 0
        and fr.is_org_active_in_revenue_month = true
        --and to_char(revenue_date, 'YYYY-MM') in ('2019-04', '2019-05', '2019-06', '2019-07')
        --and organization_id in (8828, 10570, 4140, 6031, 11294, 12443)
    group by 1, 2, 3
    order by 1, 2, 3
),

with_prev_activity as (
    select
        prev.mth + interval '1 month' as analysed_month,
        prev.organization_id,
        prev.product_type,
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
            and curr.product_type = prev.product_type

    union all

    select
        prev.mth + interval '2 month' as analysed_month,
        prev.organization_id,
        prev.product_type,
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
            and curr.product_type = prev.product_type
    where
        curr.organization_id is null
    order by 1, 2, 3, 4
),

new_orgs as (
    select
        curr.mth,
        curr.organization_id,
        curr.product_type,
        sum(curr.revenue_in_usd) as revenue_in_usd
    from
        main_data curr
        left join main_data prev
            on prev.mth = curr.mth - interval '1 month'
            and prev.organization_id = curr.organization_id
            and prev.product_type = curr.product_type
    where
        prev.organization_id is null
    group by 1, 2, 3
),

final_q as (
    select
        analysed_month,
        organization_id,
        product_type,
        prev_revenue,
        current_revenue,
        activity_type,
        revenue_diff
    from with_prev_activity
    qualify row_number() over(partition by analysed_month, organization_id, product_type order by activity_type) = 1 -- if one org is duplicated it means it has churn 1 + 2 months, we should keep only 2mths
    union all
    select
        mth,
        organization_id,
        product_type,
        null as prev_revenue,
        revenue_in_usd,
        'New' as activity_type,
        revenue_in_usd
    from new_orgs
)

select
    analysed_month,
    organization_id,
    product_type,
    activity_type,

    -- 1 month churn & retention
    count(distinct case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth') then organization_id end) as orgs_at_the_beginning,
    count(distinct case when activity_type in ('Flat', 'Downsell', 'Upsell') then organization_id end) as retained_orgs,
    -1 * count(distinct case when activity_type = 'Churn 1 mth' then organization_id end) as churned_orgs,
    count(distinct case when activity_type = 'New' then organization_id end) as new_orgs,
    count(distinct case when activity_type = 'Upsell' then organization_id end) as upsell_orgs,
    -1 * count(distinct case when activity_type = 'Downsell' then organization_id end) as downsell_orgs,

    coalesce(sum(case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth') then coalesce(prev_revenue, 0) end), 0) as mrr_at_the_beginning,
    coalesce(sum(case when activity_type in ('Flat', 'Downsell', 'Upsell') then coalesce(prev_revenue, 0) end), 0) as retained_mrr,
    -1 * coalesce(sum(case when activity_type = 'Churn 1 mth' then coalesce(prev_revenue, 0) end), 0) as churned_mrr,
    coalesce(sum(case when activity_type = 'New' then coalesce(revenue_diff, 0) end), 0) as new_mrr,
    coalesce(sum(case when activity_type = 'Upsell' then revenue_diff end), 0) as upsell_mrr,
    coalesce(sum(case when activity_type = 'Downsell' then revenue_diff end), 0) as downsell_mrr,

    -- 2 months churn & retention
    count(distinct case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth', 'Churn 2 mths') then organization_id end) as orgs_at_the_beginning_v2,
    count(distinct case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth') then organization_id end) as retained_orgs_v2,
    -1 * count(distinct case when activity_type = 'Churn 2 mths' then organization_id end) as churned_orgs_v2,

    coalesce(sum(case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth', 'Churn 2 mths') then coalesce(prev_revenue, 0) end), 0) as mrr_at_the_beginning_v2,
    coalesce(sum(case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth') then coalesce(prev_revenue, 0) end), 0) as retained_mrr_v2,
    -1 * coalesce(sum(case when activity_type = 'Churn 2 mths' then coalesce(prev_revenue, 0) end), 0) as churned_mrr_v2

from final_q
where
      analysed_month not in (date_trunc('month', current_timestamp()) + interval '1 month')
group by 1, 2, 3, 4
order by 1, 2, 3

/*
TEST RESULTS:

select analysed_month,
       sum(orgs_at_the_beginning) orgs_at_the_beginning,
       sum(churned_orgs) churned_orgs,
       sum(ratained_orgs) retained_orgs,
       sum(new_orgs) new_orgs,
       sum(ratained_orgs) / nullif(sum(orgs_at_the_beginning),0) org_retention_rate,
       sum(-1 * churned_orgs) / nullif(sum(orgs_at_the_beginning),0) org_churn_rate,
       sum(ratained_orgs_v2) / nullif(sum(orgs_at_the_beginning_v2),0) org_retention_rate_v2,
       sum(-1 * churned_orgs_v2) / nullif(sum(orgs_at_the_beginning_v2),0) org_churn_rate_v2,

       sum(mrr_at_the_beginning) mrr_at_the_beginning,
       sum(-1 * churned_mrr) churned_mrr,
       sum(retained_mrr) retained_mrr,
       sum(retained_mrr) / nullif(sum(mrr_at_the_beginning), 0) mrr_retention_rate,
       sum(-1 * churned_mrr) / nullif(sum(mrr_at_the_beginning), 0) mrr_churn_rate,
       sum(retained_mrr_v2) / nullif(sum(mrr_at_the_beginning_v2), 0) mrr_retention_rate_v2,
       sum(-1 * churned_mrr_v2) / nullif(sum(mrr_at_the_beginning_v2), 0) mrr_churn_rate_v2,

       sum(new_mrr) new_mrr,
       sum(upsell_mrr) upsell_mrr,
       sum(downsell_mrr) downsell_mrr,
       sum(churned_mrr) churned_mrr,

       sum(mrr_at_the_beginning + upsell_mrr + downsell_mrr + churned_mrr) / nullif(sum(mrr_at_the_beginning), 0) net_retention_rate,
       sum(mrr_at_the_beginning_v2 + upsell_mrr + downsell_mrr + churned_mrr_v2) / nullif(sum(mrr_at_the_beginning_v2), 0) net_retention_rate_v2
from DEV_ANALYTICS.dbt_success.churn_and_retention
group by 1
order by 1;

 */