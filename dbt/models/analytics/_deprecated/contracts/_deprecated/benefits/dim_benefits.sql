{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["eor", "hourly", "transform"],
    enabled = False
) }}

select
    benefit_id,
    name,
    description,
    created_at,
    updated_at
from {{ ref('stg_deel_benefits__benefits') }}
