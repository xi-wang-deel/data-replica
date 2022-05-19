{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["hourly", "revenue"]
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

initial_activity as (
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
        analysed_month as subscription_start,
        current_revenue as mrr_start
    from
        initial_activity
    qualify row_number() over(partition by organization_id order by analysed_month asc) = 1
),

last_month_by_org as (
    select
        organization_id,
        current_revenue as final_revenue
    from
        initial_activity
    where analysed_month not in (date_trunc('month', current_timestamp()), date_trunc('month', current_timestamp()) + interval '1 month', date_trunc('month', current_timestamp()) + interval '2 months')
    qualify row_number() over(partition by organization_id order by analysed_month desc) = 1
),

latest_churn_by_org as (
    select
        organization_id,
        analysed_month as latest_churn_date
    from
        initial_activity
    where activity_type = 'Churn 2 mths'
        and analysed_month not in (date_trunc('month', current_timestamp()), date_trunc('month', current_timestamp()) + interval '1 month', date_trunc('month', current_timestamp()) + interval '2 months')
    qualify row_number() over(partition by organization_id order by analysed_month desc) = 1
),

is_last_month_churn as (
    select
        organization_id,
        activity_type = 'Churn 2 mths' as latest_is_churn
    from
        initial_activity
    where analysed_month not in (date_trunc('month', current_timestamp()), date_trunc('month', current_timestamp()) + interval '1 month', date_trunc('month', current_timestamp()) + interval '2 months')
    qualify row_number() over(partition by organization_id order by analysed_month desc) = 1
),

initial_activity_with_stats as (
    select
        ia.analysed_month,
        ia.organization_id,
        fmbo.subscription_start,
        fmbo.mrr_start,
        lmbo.final_revenue,
        lcbo.latest_churn_date,
        ilmc.latest_is_churn,
        ia.prev_revenue,
        ia.current_revenue,
        ia.activity_type,
        ia.revenue_diff
    from
        initial_activity ia
        left join first_month_by_org fmbo
            on fmbo.organization_id = ia.organization_id
        left join last_month_by_org lmbo
            on lmbo.organization_id = ia.organization_id
        left join is_last_month_churn ilmc
            on ilmc.organization_id = ia.organization_id
        left join latest_churn_by_org lcbo
            on lcbo.organization_id = ia.organization_id
),

final_lag as (
    select
        lag(ia.activity_type) over (partition by ia.organization_id order by ia.analysed_month asc) as prev_activity_type,
        lag(ia.prev_revenue) over (partition by ia.organization_id order by ia.analysed_month asc) as prev_revenue_2mth,
        ia.current_revenue - coalesce(ia.prev_revenue, (case
            when activity_type = 'New' and prev_activity_type = 'Churn 2 mths' then 0
            else prev_revenue_2mth
        end), 0) as revenue_diff_v2,
        case
            when ia.analysed_month = ia.subscription_start then 'New'
            when ia.activity_type = 'New'
                and prev_activity_type = 'Churn 1 mth' then 'Returning 1 mth'
            when ia.activity_type = 'New'
                and prev_activity_type = 'Churn 2 mths' then 'Returning 2 mths'
            else ia.activity_type
        end as activity_type_v2,
        case when activity_type_v2 = 'Returning 2 mths' then lag(ia.analysed_month) over (partition by ia.organization_id order by ia.analysed_month asc) end as prev_churn_date,
        *
    from
        initial_activity_with_stats ia
)

select
    f.analysed_month,
    f.organization_id,
    f.activity_type_v2 as activity_type,
    f.prev_churn_date,
    f.latest_churn_date,
    f.latest_is_churn,
    case
          when f.activity_type_v2 = 'Churn 2 mths' and ((f.latest_churn_date != f.analysed_month) or f.latest_is_churn = false) then 'Churn and Return'
          when f.activity_type_v2 = 'Churn 2 mths' and f.latest_churn_date = f.analysed_month and f.latest_is_churn = true then 'Churn Final'
          else 'N/A'
    end as churn_return_status,
    f.subscription_start,
    f.mrr_start,
    coalesce(f.final_revenue,0) as latest_revenue,

    -- 2 months churn & retention
    count(distinct case when f.activity_type_v2 in ('New', 'Returning 2 mths') then f.organization_id end) as new_orgs_v2,
    count(distinct case when f.activity_type_v2 in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth', 'Returning 1 mth', 'Churn 2 mths') then f.organization_id end) as orgs_at_the_beginning_v2,
    count(distinct case
                    when f.activity_type_v2 = 'Upsell' then f.organization_id
                    when f.activity_type_v2 = 'Returning 1 mth' and f.revenue_diff_v2 > 0 then f.organization_id
                end) as upsell_orgs_v2,
    -1 * count(distinct case
                    when f.activity_type_v2 = 'Downsell' then f.organization_id
                    when f.activity_type_v2 = 'Returning 1 mth' and f.revenue_diff_v2 < 0 then f.organization_id
                end) as downsell_orgs_v2,
    -1 * count(distinct case when f.activity_type_v2 = 'Churn 2 mths' then f.organization_id end) as churned_orgs_v2,
    count(distinct case when f.activity_type_v2 in ('Flat', 'Downsell', 'Upsell', 'Returning 1 mth', 'Churn 1 mth') then f.organization_id end) as retained_orgs_v2,

    coalesce(sum(case when f.activity_type_v2 in ('New', 'Returning 2 mths') then coalesce(f.revenue_diff_v2, 0) end), 0) as new_mrr_v2,
    coalesce(sum(case
                    when f.activity_type_v2 in ('Flat', 'Downsell', 'Upsell', 'Churn 1 mth') then coalesce(f.prev_revenue, 0)
                    when f.activity_type_v2 = 'Returning 2 mths' then 0
                    else coalesce(f.prev_revenue_2mth, 0)
                end), 0) as mrr_at_the_beginning_v2,
    coalesce(sum(case
                    when f.activity_type_v2 = 'Churn 1 mth' then -1 * coalesce(f.prev_revenue, 0)
                end), 0) as churn_1mth_ph,
    coalesce(sum(case
                    when f.activity_type_v2 = 'Upsell' then f.revenue_diff_v2
                    when f.activity_type_v2 = 'Returning 1 mth' and f.revenue_diff_v2 > 0 then f.revenue_diff_v2
                end), 0) as upsell_mrr_v2,
    coalesce(sum(case
                    when f.activity_type_v2 = 'Downsell' then f.revenue_diff_v2
                    when f.activity_type_v2 = 'Returning 1 mth' and f.revenue_diff_v2 < 0 then f.revenue_diff_v2
                end), 0) as downsell_mrr_v2,
    -1 * coalesce(sum(case when f.activity_type_v2 = 'Churn 2 mths' then coalesce(f.prev_revenue, 0) end), 0) as churned_mrr_v2,
    coalesce(sum(case
                    when f.activity_type_v2 in ('Flat', 'Downsell', 'Upsell') then coalesce(f.prev_revenue, 0)
                    when f.activity_type_v2 in ('Returning 1 mth') then coalesce(f.prev_revenue_2mth, 0)
                end), 0) as retained_mrr_v2,

    --current revenue field inorder to measure changes within each month
    coalesce(sum(case when f.activity_type_v2 in ('New', 'Flat', 'Downsell', 'Upsell', 'Returning 1 mth', 'Churn 1 mth', 'Returning 2 mths', 'Churn 2 mths') then coalesce(f.current_revenue, 0) end), 0) as current_revenue,
    -- count of currently active orgs - this does not count orgs with 2m churn
    count(distinct case when f.activity_type_v2 in ('New', 'Flat', 'Downsell', 'Upsell', 'Returning 1 mth', 'Churn 1 mth', 'Returning 2 mths') then f.organization_id end) as active_org


from final_lag f
where
      f.analysed_month not in (date_trunc('month', current_timestamp()) + interval '1 month', date_trunc('month', current_timestamp()) + interval '2 months')
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
order by 1, 2, 3

