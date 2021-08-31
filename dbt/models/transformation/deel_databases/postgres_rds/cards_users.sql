{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, firstName as first_name, lastName as last_name, serviceId as service_id, reference
from {{ source('postgres_rds_cards', 'users') }}
