-- rpt_cs_reporting_tool_usage.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
) }}

with 

arr as (
    select
        reporting_month,
        organization_id,
        sum(saas_revenue_usd * 12) as arr_usd

    from
        {{ ref('fact_success_organization_monthly') }}

    group by
        1,
        2
),

cumulative_arr as (
    select
        reporting_month,
        organization_id,
        sum(arr_usd) over (partition by reporting_month order by arr_usd desc) as cumulative_arr_usd,
        row_number() over (partition by reporting_month order by arr_usd asc) as rank_asc_arr_usd

    from
        arr
),

hvc as (
    select
        ca.reporting_month,
        ca.organization_id,
        ca.cumulative_arr_usd,
        ta.cumulative_arr_usd as total_arr_usd,
        ca.cumulative_arr_usd / nullif(total_arr_usd, 0) as perc_total_arr_usd,
        coalesce(perc_total_arr_usd <= 0.8, false) as is_high_value_client

    from
        cumulative_arr as ca
        inner join cumulative_arr as ta
            on
                -- rank = 1 corresponds to lowest arr_usd, which corresponds to the max cumulative_arr_usd (total_arr_usd)
                ca.reporting_month = ta.reporting_month
                and ta.rank_asc_arr_usd = 1
),

calculation as (
    select
        date_trunc(month, mdbpod.reporting_date) as reporting_month,
        mdbpod.organization_id,
        hvc.is_high_value_client,
        round(sum(mdbpod.count_dashboards)) as dashboard_usage,
        round(sum(mdbpod.count_custom_data_reports)) as custom_data_report_usage,
        dashboard_usage + custom_data_report_usage as reporting_usage,
        case
            when reporting_usage < 10 then 'low usage'
            when reporting_usage between 10 and 49 then 'medium usage'
            when reporting_usage > 49 then 'high usage'
        end as reporting_usage_level

    from
        {{ ref('metrics_deelhr__bu_product_org_daily') }} as mdbpod
        left join hvc 
            on
                date_trunc(month, mdbpod.reporting_date) = hvc.reporting_month
                and mdbpod.organization_id = hvc.organization_id

    group by
        all
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
        organization_id,

        -- Dates / Timestamps --
        reporting_month,

        -- Booleans --
        is_high_value_client,

        -- Strings --
        reporting_usage_level,

        -- Numeric --
        dashboard_usage,
        custom_data_report_usage,
        reporting_usage

    from
        calculation
)

select 
    *

from 
    final
