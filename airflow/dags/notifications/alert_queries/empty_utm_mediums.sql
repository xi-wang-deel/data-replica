-- Grab all rows from attribution except where utm_source = 'direct'; NULL values for UTM Medium are expected there

with attribution as (
    select *
    from analytics.dbt_marketing.attribution
    where
        (utm_source != 'direct' or utm_source is null)
        and touched_at > current_date - 14
),

-- Calculate the % of prospects each day where UTM Medium is NULL
daily_null_ratio as (
    select
        touched_at::date as touched_date,
        count(distinct case when utm_medium is null then prospect_id end ) as num_null_prospects,
        count(distinct prospect_id) as num_prospects,
        1.0 * num_null_prospects / nullif(num_prospects, 0) as utm_null_ratio
    from attribution
    group by 1
),

-- Get mean and standard deviation for % NULL mediums for the previous 7 days for each touch date
with_previous as (
    select
        *,
        avg(utm_null_ratio) over (
            order by touched_date
            rows between 7 preceding and 1 preceding
        ) as avg_utm_null_ratio_last_7d,
        stddev(utm_null_ratio) over (
            order by touched_date
            rows between 7 preceding and 1 preceding
        ) as stddev_utm_null_ratio_last_7d
    from daily_null_ratio
),

-- Calculate the diff between current value and last 7 day's mean for each touch date, and the number of standard
-- deviations that equates to
with_calculations as (
    select
        *,
        utm_null_ratio - avg_utm_null_ratio_last_7d as utm_null_ratio_diff,
        1.0 * utm_null_ratio_diff / nullif(stddev_utm_null_ratio_last_7d, 0) as utm_null_ratio_diff_std_dev
    from with_previous
)

-- Raise an alert if yesterday's NULL medium ratio is more than 3 std devs higher than last 7 days' mean
select true
from with_calculations
where touched_date = current_date - 1
  and utm_null_ratio_diff_std_dev > 3
