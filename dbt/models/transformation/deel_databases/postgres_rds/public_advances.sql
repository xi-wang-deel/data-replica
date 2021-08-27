{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, approvedAt as approved_at, discountAmount as discount_amount
from {{ source('postgres_rds_public', 'advances') }}
