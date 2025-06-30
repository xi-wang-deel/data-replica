-- stg_google_sheets_deel__horseman_subregion_sqo_targets_2025.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with targets as (
    select
        -- Timestamps
        to_date(month) as target_month,
        -- Strings
        region,
        sub_region,
        segment,
        coalesce(sub_segment, segment) as sub_segment,
        iff(qualifying_source = 'Other', 'no_qualifying_source_category_attributed', qualifying_source) as qualifying_source_category,
        lower(product) as primary_product_code,
        -- Numerics
        coalesce(nullif(new_logo_sqo, '')::number, 0) as opportunities_new_logo_sales_qualified_target,
        coalesce(nullif(new_logo_mrr, '')::number, 0) as expected_mrr_new_logo_target,
        coalesce(nullif(cross_sell_sqo, '')::number, 0) as opportunities_cross_sell_sales_qualified_target,
        coalesce(nullif(cross_sell_mrr, '')::number, 0) as expected_mrr_cross_sell_target
    from {{ source('google_sheets_inhouse_ingestion', 'horseman_subregion_sqo_targets_2025') }}
    where to_date(plan_version) = '2025-01-01'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['target_month', 'region', 'sub_region', 'segment', 'sub_segment',
            'qualifying_source_category', 'primary_product_code']) }} as unique_key,
        *
    from targets
)

select *
from final
