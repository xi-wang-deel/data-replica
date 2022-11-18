{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    answer_id,
    answered_by_id,
    organization_id,
    skipped,
    created_at,
    updated_at
from {{ active_snapshot('integration_survey_answers_snapshot') }}