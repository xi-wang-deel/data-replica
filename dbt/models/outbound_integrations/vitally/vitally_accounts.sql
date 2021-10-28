{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "vitally",
    tags = ["transform"]
)}}

select
       organization_id,
       created_date

from {{ref('dim_organization')}} po
