{{config(
    materialized = "table",
    schema = "stitch_transferwisedata",
    tags = ["stitch_transferwisedata"]
)}}

select 
    Id as id,
    'Exchange Rate Date'  as created_at,
    Fee as fee,
    'Source Currency' as source_currency,
    'Target Currency' as target_currency,
    Status,
    'Submit time' as paid_at,
    'Amount paid by' as amount_paid,
    'Amount converted' as amount_converted
from {{ source('stitch_transferwisedata', 'transfers__2_') }}
