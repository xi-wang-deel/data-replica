{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, firstName, lastName, serviceId
from {{ source('postgres_rds_cards', 'users') }}
