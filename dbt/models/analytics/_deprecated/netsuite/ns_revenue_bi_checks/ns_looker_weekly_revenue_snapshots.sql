{{ config(
    materialized = "incremental",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["weekly_ns_looker_diff"],
    on_schema_change = "sync_all_columns",
    enabled = false
) }}

with combined_streams as (
    (

        select
            revenue_stream_id,
            comparison_outcome, 
            revenue_month,
            sum(looker_revenue) as looker_revenue,
            sum(ns_revenue) as ns_revenue
        from
            {{ ref('ns_revenue_check_stream_1') }}
        group by 1,2,3
    )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_2') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome,
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_4') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_5') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_7') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_8') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_9') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_10') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_11') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_13') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_14') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_16') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_17') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_18') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_19') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_20') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_23') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_24') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_25') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_26') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_28') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_29') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_32') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_34') }}
            group by 1,2,3
        )
    union all
        (
            select
                revenue_stream_id,
                comparison_outcome, 
                revenue_month,
                sum(looker_revenue) as looker_revenue,
                sum(ns_revenue) as ns_revenue
            from
                {{ ref('ns_revenue_check_stream_37') }}
            group by 1,2,3
        )
)
select
    current_timestamp as run_timestamp,
    revenue_stream_id,
    looker_revenue,
    ns_revenue,
    comparison_outcome, 
    revenue_month::date as revenue_month,
    {{ dbt_utils.generate_surrogate_key(['run_timestamp', 'revenue_stream_id']) }} as unique_key
from
    combined_streams
order by
    2,
    5
