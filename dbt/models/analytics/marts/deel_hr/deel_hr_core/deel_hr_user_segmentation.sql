-- deel_hr_user_segmentation.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}

with activation_data as (

    select
        organization_id,
        min(case when has_habit_moment_on_date then reporting_date end) as habit_date

    from {{ ref('int_deel_hr_activation') }}
    group by 1
),

segmentation_data as (
    select
        act.organization_id,
        org.company_size_segment,
        date_trunc('month', act.habit_date) as habit_month,
        date_trunc('month', met.reporting_date) as reporting_month,
        datediff('month', habit_month, reporting_month) as month_diff,
        iff(month_diff >= 12, 12, month_diff) as month_diff_normalized,
        iff(sum(met.count_workflows_used) > 0, 1, 0)
        + iff(sum(met.count_custom_fields_used) > 0, 1, 0)
        + iff(sum(met.count_dashboards) > 0, 1, 0)
        + iff(sum(met.count_custom_data_reports) > 0, 1, 0)
        + iff(sum(met.count_mass_edits) > 0, 1, 0)
        + iff(sum(met.count_org_chart) > 0, 1, 0)
        + iff(sum(met.count_time_offs) > 0, 1, 0) as count_features_used,
        sum(
            met.count_custom_fields_used
            + met.count_dashboards
            + met.count_custom_data_reports
            + met.count_mass_edits
            + met.count_org_chart
            + met.count_time_offs
            + met.count_workflows_used
        ) as sum_total_actions
    from {{ ref('int_organization_deelhr_daily') }} as met
        inner join activation_data as act
            on met.organization_id = act.organization_id
        inner join {{ ref('base_organization') }} as org
            on met.organization_id = org.organization_id
    where met.reporting_date >= act.habit_date
    group by all
),

cohorts as (
    select
        month_diff_normalized,
        company_size_segment,
        avg(sum_total_actions) as avg_total_actions,
        avg(count_features_used) as avg_features_used,
        percentile_cont(0.25) within group (order by sum_total_actions) as p25_total_actions,
        percentile_cont(0.5) within group (order by sum_total_actions) as p50_total_actions,
        percentile_cont(0.75) within group (order by sum_total_actions) as p75_total_actions,
        percentile_cont(0.25) within group (order by count_features_used) as p25_features_used,
        percentile_cont(0.5) within group (order by count_features_used) as p50_features_used,
        percentile_cont(0.75) within group (order by count_features_used) as p75_features_used
    from
        segmentation_data
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['sd.organization_id', 'sd.reporting_month']) }} as unique_record_id,
        sd.organization_id,
        sd.company_size_segment,
        sd.habit_month,
        sd.reporting_month,
        sd.month_diff_normalized,
        sd.sum_total_actions,
        sd.count_features_used,
        co.p25_total_actions,
        co.p50_total_actions,
        co.p75_total_actions,
        co.p25_features_used,
        co.p50_features_used,
        co.p75_features_used,
        case
            when sd.sum_total_actions = 0 then 'Inactive'
            when sd.sum_total_actions > 0 and sd.sum_total_actions <= co.p25_total_actions then 'Casual'
            when sd.sum_total_actions > co.p25_total_actions and sd.sum_total_actions <= co.p75_total_actions then 'Core'
            when sd.sum_total_actions > co.p75_total_actions then 'Power'
        end as user_segment

    from
        segmentation_data as sd
        left join
            cohorts as co
            on
                sd.company_size_segment = co.company_size_segment
                and sd.month_diff_normalized = co.month_diff_normalized
)

select *
from final
