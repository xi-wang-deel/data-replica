{{config(
    materialized = "table",
    schema = "stitch_rds",
    tags = ["stitch_rds"]
)}}

select
    f.id,
    f.createdAt as created_at,
    f."FROM" as from_currency,
    f."TO" to_currency,
    f.rate
from {{ source('stitch_rds', 'forex') }} f

