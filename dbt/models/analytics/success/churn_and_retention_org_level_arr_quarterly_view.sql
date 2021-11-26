{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["revenue"]
) }}

with main_data as (
    select
           date_trunc('quarter', revenue_date) qr,
           organization_id,
           round(sum(revenue_in_usd))*12 arr_in_usd
    from
        {{ref('fact_revenues')}} fr
        join {{ref('dim_revenue_stream')}} dr
            on dr.revenue_stream_id = fr.revenue_stream_id
    where
        revenue_in_usd > 0
        --and to_char(revenue_date, 'YYYY-MM') in ('2019-04', '2019-05', '2019-06', '2019-07')
        --and organization_id in (8828, 10570, 4140, 6031, 11294, 12443)
    group by 1, 2
    order by 1, 2
),

with_prev_activity as (
    select
        prev.qr + interval '1 quarter' analysed_quarter,
        prev.organization_id,
        prev.arr_in_usd prev_arr,
        curr.arr_in_usd current_arr,
        case
           when curr.arr_in_usd is null then 'Churn 1 quarter'
           when curr.arr_in_usd - prev.arr_in_usd < -120 then 'Downsell'
           when curr.arr_in_usd - prev.arr_in_usd between -120 and 120 then 'Flat'
           when curr.arr_in_usd - prev.arr_in_usd > 120 then 'Upsell'
        end as activity_type,
        curr.arr_in_usd - prev.arr_in_usd as arr_diff
    from
        main_data prev
        left join main_data curr
            on curr.qr = prev.qr + interval '1 quarter'
            and curr.organization_id = prev.organization_id
),

new_orgs as (
    select
        curr.qr,
        curr.organization_id,
        sum(curr.arr_in_usd) arr_in_usd
    from
        main_data curr
        left join main_data prev
            on prev.qr = curr.qr - interval '1 quarter'
            and prev.organization_id = curr.organization_id
    where
        prev.organization_id is null
    group by 1, 2
),

final_q as (
    select
        analysed_quarter,
        organization_id,
        prev_arr,
        current_arr,
        activity_type,
        arr_diff
    from with_prev_activity
    qualify row_number() over(partition by analysed_quarter, organization_id order by activity_type) = 1 -- if one org is duplicated it means it has churn 1 + 2 months, we should keep only 2mths
    union all
    select
        qr,
        organization_id,
        null,
        arr_in_usd,
        'New',
        arr_in_usd
    from new_orgs
)

select
    analysed_quarter,
    organization_id,
    activity_type,

    -- 1 month churn & retention
    count(distinct case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 quarter') then ORGANIZATION_ID end) orgs_at_the_beginning,
    count(distinct case when activity_type in ('Flat', 'Downsell', 'Upsell') then ORGANIZATION_ID end) ratained_orgs,
    -1 * count(distinct case when activity_type = 'Churn 1 quarter' then ORGANIZATION_ID end) churned_orgs,
    count(distinct case when activity_type = 'New' then ORGANIZATION_ID end) new_orgs,
    count(distinct case when activity_type = 'Upsell' then ORGANIZATION_ID end) upsell_orgs,
    -1 * count(distinct case when activity_type = 'Downsell' then ORGANIZATION_ID end) downsell_orgs,

    coalesce(sum(case when activity_type in ('Flat', 'Downsell', 'Upsell', 'Churn 1 quarter') then coalesce(prev_arr, 0) end), 0) arr_at_the_beginning,
    coalesce(sum(case when activity_type in ('Flat', 'Downsell', 'Upsell') then coalesce(prev_arr, 0) end), 0) retained_arr,
    -1 * coalesce(sum(case when activity_type = 'Churn 1 quarter' then coalesce(prev_arr, 0) end), 0) churned_arr,
    coalesce(sum(case when activity_type = 'New' then coalesce(arr_diff, 0) end), 0) new_arr,
    coalesce(sum(case when activity_type = 'Upsell' then arr_diff end), 0) upsell_arr,
    coalesce(sum(case when activity_type = 'Downsell' then arr_diff end), 0) downsell_arr

from final_q
where
      analysed_quarter not in (date_trunc('quarter', current_timestamp()) + interval '1 quarter')
group by 1, 2, 3
order by 1, 2, 3

/*
TEST RESULTS:

select analysed_quarter,
       sum(orgs_at_the_beginning) orgs_at_the_beginning,
       sum(churned_orgs) churned_orgs,
       sum(ratained_orgs) retained_orgs,
       sum(new_orgs) new_orgs,
       sum(ratained_orgs) / nullif(sum(orgs_at_the_beginning),0) org_retention_rate,
       sum(-1 * churned_orgs) / nullif(sum(orgs_at_the_beginning),0) org_churn_rate,

       sum(arr_at_the_beginning) arr_at_the_beginning,
       sum(retained_arr) retained_arr,
       sum(churned_arr) churned_arr,
       sum(retained_arr) / nullif(sum(arr_at_the_beginning), 0) arr_retention_rate,
       sum(-1 * churned_arr) / nullif(sum(arr_at_the_beginning), 0) arr_churn_rate,

       sum(new_arr) new_arr,
       sum(upsell_arr) upsell_arr,
       sum(downsell_arr) downsell_arr
from DEV_ANALYTICS.dbt_success.churn_and_retention_org_level_arr_quarterly_view
group by 1
order by 1;

 */