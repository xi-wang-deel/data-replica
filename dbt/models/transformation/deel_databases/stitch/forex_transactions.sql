{{config(
    materialized = "table",
    schema = "stitch_rds",
    tags = ["stitch_rds"]
)}}

select 
    id,
    createdAt as created_at,
    fromAmount as amount,
    type,
    provider,
    state,
    notes
from {{ source('stitch_rds', 'forexTransactions') }}
