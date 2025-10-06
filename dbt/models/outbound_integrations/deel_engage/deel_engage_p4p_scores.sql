-- deel_engage_p4p_scores.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "deel_engage",
) }}

with p4p_scores as (
    select
        reference_date,
        snapshot_date,
        reporting_month,
        employee_email,
        employee_name,
        manager_name,
        manager_route,
        team,
        team_route,
        total_score,
        kpi_scores,
        snapshot_key
    from {{ ref('fact_ops_p4p_scores_incremental') }}
)

select * from p4p_scores
