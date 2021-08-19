{{config(
    materialized = "table",
    database = "dev_analytics" if target.name == "dev_env" else "analytics",
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions"]
)}}

select id, email, name, country
from {{ref('dim_contractors_')}}