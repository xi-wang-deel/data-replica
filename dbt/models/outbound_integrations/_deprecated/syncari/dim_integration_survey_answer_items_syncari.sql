{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "syncari",
    tags = ["postgres_rds_dimensions", "hourly", "transform"],
    enabled = false
) }}

select *
from
    {{ ref('dim_integration_survey_answer_items') }}
