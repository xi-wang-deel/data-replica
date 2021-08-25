{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id
from {{ source('postgres_rds_public', 'advances') }}
