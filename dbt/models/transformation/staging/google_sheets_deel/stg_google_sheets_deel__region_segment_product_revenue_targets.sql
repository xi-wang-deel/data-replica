-- stg_google_sheets_deel__region_segment_product_revenue_targets.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['to_date(month)', 'region', 'subregion', 'segment', 'product']) }} as unique_key,
        -- Timestamps
        to_date(month) as target_month,
        -- Strings
        region,
        subregion as sub_region,
        segment,
        product,
        -- Numerics
        nullif(mrr_target, '')::float as saas_revenue_target
    from
        {{ source('google_sheets_inhouse_ingestion', 'region_segment_product_revenue_targets') }}
)

select *
from final
