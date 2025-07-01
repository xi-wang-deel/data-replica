-- stg_google_sheets_deel__subregion_revenue_targets_2025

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
        lower(product) as primary_product_code,

        -- Numerics
        coalesce(nullif(new_logo_revenue, '')::float, 0) as revenue_new_logo_target,
        coalesce(nullif(new_logos, '')::float, 0) as organizations_new_logo_target,
        coalesce(nullif(cross_sell_revenue, '')::float, 0) as revenue_cross_sell_target,
        coalesce(nullif(cross_sell_logos, '')::number, 0) as organizations_cross_sell_target,
        coalesce(nullif(existing_business_revenue, '')::float, 0) as revenue_existing_business_target,
        coalesce(nullif(ramped_outbound_sdr, '')::float, 0) as outbound_sdr_ramped_target,
        coalesce(nullif(ramped_gwc, '')::float, 0) as gwc_ramped_target,
        coalesce(nullif(ramped_ae, '')::float, 0) as ae_ramped_target
    from {{ source('google_sheets_inhouse_ingestion', 'subregion_revenue_targets_2025') }}
    where plan_version = '2025-01-01'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['target_month', 'region', 'sub_region', 'segment', 'sub_segment',
            'primary_product_code']) }} as unique_key,
        *
    from targets
)

select *
from final
