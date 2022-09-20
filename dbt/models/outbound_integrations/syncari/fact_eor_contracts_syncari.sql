{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "syncari",
    tags = ["hourly", "eor"]
) }}

select *
from
    {{ ref('fact_eor_contracts') }}