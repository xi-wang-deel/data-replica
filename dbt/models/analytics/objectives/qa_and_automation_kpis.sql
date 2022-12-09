{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    p._row as row_id,
    p.ee as employees,
    p.ee_with_issues,
    p.categories_with_issues,
    p.cycle,
    p.target,
    p.target_1

from
{{ source('google_sheets', 'qa_and_automation_kpis') }} as p


