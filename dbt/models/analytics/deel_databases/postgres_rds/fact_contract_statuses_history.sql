-- fact_contract_statuses_history

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

with final as (
    select
        -- IDs
        contract_id,

        -- Strings
        contract_type,
        kpi,
        previous_status,
        status,

        -- Numbers
        time_diff_hours,
        time_diff_minutes,

        -- Booleans
        is_most_recent,
        is_quote_ammendment,

        -- Timestamps
        previous_status_updated_at,
        status_updated_at

    from {{ ref('int_contract_statuses_history') }}
)

select * from final
