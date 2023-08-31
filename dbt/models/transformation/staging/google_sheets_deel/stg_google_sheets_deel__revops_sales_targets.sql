-- stg_google_sheets_deel__revops_sales_targets.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- Timestamps
        month as target_month,
        -- Strings
        geography as region,
        region as sub_region,
        tier,
        segment_ as segment,
        horsemen,
        metric,
        -- Numerics
        target
    from -- raw.google_sheets.revops_sales_targets
        {{ source('google_sheets', 'revops_sales_targets') }}
)

select *
from final
