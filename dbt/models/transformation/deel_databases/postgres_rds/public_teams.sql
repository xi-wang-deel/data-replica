{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, name, ISDEELSHIELD
from {{ source('postgres_rds_public', 'teams') }}