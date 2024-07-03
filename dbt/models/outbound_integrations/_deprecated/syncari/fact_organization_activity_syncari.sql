-- fact_organization_activity_syncari.sql

{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "syncari",
    tags = ["hourly", "revenue"],
    enabled = False
) }}

select *
from
    {{ ref('fact_organization_activity') }}
