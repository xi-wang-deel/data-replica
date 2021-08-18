{{config({
    "materialized": "table",
    "database": "analytics",
    "schema": "revenue",
    "tags": ["revenue_dimensions"]
  })
}}

select *
from  {{ref('dim_revenue_streams_')}}