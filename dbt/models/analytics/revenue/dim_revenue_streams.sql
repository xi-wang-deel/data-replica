{{ config(
    materialized = "table",
    database = "dev_analytics" if target.name == "dev_env" else "analytics",
    schema = "revenue",
    tags = ["revenue_dimensions"]
) }}

select *
from  {{ref('dim_revenue_streams_')}}