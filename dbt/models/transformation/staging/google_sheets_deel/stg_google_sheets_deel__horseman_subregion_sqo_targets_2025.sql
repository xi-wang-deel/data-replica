-- stg_google_sheets_deel__horseman_subregion_sqo_targets_2025.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['to_date(month)', 'region', 'sub_region', 'segment', 'sub_segment',
            'qualifying_source', 'lower(product)']) }} as unique_key,
        -- Timestamps
        to_date(month) as target_month,
        -- Strings
        region,
        sub_region,
        segment,
        sub_segment,
        iff(qualifying_source = 'Other', 'no_qualifying_source_category_attributed', qualifying_source) as qualifying_source_category,
        lower(product) as primary_product_code,
        -- Numerics
        coalesce(new_logo_sqo, 0) as opportunities_new_logo_sales_qualified_target,
        coalesce(new_logo_mrr, 0) as expected_mrr_new_logo_target,
        coalesce(cross_sell_sqo, 0) as opportunities_cross_sell_sales_qualified_target,
        coalesce(cross_sell_mrr, 0) as expected_mrr_cross_sell_target
    from {{ source('google_sheets', 'horseman_subregion_sqo_targets_2025') }}
    where plan_version = '2025-01-01'
)

select *
from final
