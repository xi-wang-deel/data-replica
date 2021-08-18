{{config({
    "materialized": "table",
    "database": "analytics",
    "schema": "postgres_rds",
    "tags": ["postgres_rds_dimensions"]
  })
}}

select id, email, name, country
from {{ref('dim_contractors_')}}