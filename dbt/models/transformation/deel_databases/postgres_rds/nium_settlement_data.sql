{{config(
    materialized = "table",
    schema = "stitch_niumsettlementdata",
    tags = ["stitch_niumsettlementdata"]
)}}

select 
    null as id,
    'Created_date__ti' as created_at,
    'Created_date__ti' as paid_at,
    'Interchange fee__de' as amount,
    'Ref number' as ref_number,
    'Authorization code__de' as auth_code
from {{ source('stitch_niumsettlementdata', 'settlement') }}
