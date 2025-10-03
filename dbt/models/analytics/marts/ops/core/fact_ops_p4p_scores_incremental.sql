--fact_ops_p4p_scores_incremental.sql

{{
    config(
        materialized='incremental',
        transient = false,
        unique_key=['snapshot_key'],
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        full_refresh = var('force_full_refresh_p4p_scores', false),
        on_schema_change = 'append_new_columns',
        schema = 'ops',
        tags = ['daily']
    )
}}

/*
All the scores are calculated up to t-1, we use an incremental logic to generate an immutable source of truth for the score values.
The scores will be appended to the incremental table with the following criteria:
- If the day of the month is before the 6th, we append the scores for the previous and current month
- For the rest of the days, we append only the current month

This way we generate fresh data every day, and allow for all the monthly KPIs to be completed and final by day 6 of the following month.

Note: the model config is set to never perform a full refresh, so data is never lost.
In the case a full refresh is needed, pass the following flag to the command line --vars '{force_full_refresh_p4p_scores: true}'

*/

with ops_p4p_scores as (
    select
        *,
        dateadd('day', -1, current_date()) as reference_date, -- All the metrics are calculated up to the previous day in int_ops_p4p_individual_metrics
        current_date() as snapshot_date
    from {{ ref('fact_ops_p4p_score_calculation') }}
),

final as (
    select
        scores.reference_date,
        scores.snapshot_date,
        scores.reporting_month,
        scores.employee_email,
        scores.employee_name,
        scores.manager_name,
        scores.manager_route,
        scores.team,
        scores.team_route,
        scores.total_score,
        scores.kpi_scores,
        {{ dbt_utils.generate_surrogate_key(['scores.snapshot_date', 'scores.unique_key']) }} as snapshot_key -- Unique snapshot key combining month, employee and snapshot date
    from ops_p4p_scores as scores
    where
        (
            -- If day of month is 1-5, include current and previous month
            (date_part('day', scores.reference_date) between 1 and 5 and scores.reporting_month in (
                date_trunc('month', scores.reference_date),
                date_trunc('month', dateadd('month', -1, scores.reference_date))
            ))
            -- Otherwise, only include current month
            or
            (date_part('day', scores.reference_date) > 5 and scores.reporting_month = date_trunc('month', scores.reference_date))
        )
    {% if is_incremental() %}
        and scores.snapshot_date > (select max(existing.snapshot_date) from {{ this }} as existing) -- Only take new snapshot dates in incremental runs
    {% endif %}
)

select * from final
