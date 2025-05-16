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
        coalesce(new_logo_revenue, 0) as revenue_new_logo_target,
        coalesce(new_logos, 0) as organizations_new_logo_target,
        coalesce(cross_sell_revenue, 0) as revenue_cross_sell_target,
        coalesce(cross_sell_logos, 0) as organizations_cross_sell_target,
        coalesce(existing_business_revenue, 0) as revenue_existing_business_target,
        coalesce(ramped_outbound_sdr, 0) as outbound_sdr_ramped_target,
        coalesce(ramped_gwc, 0) as gwc_ramped_target,
        coalesce(ramped_ae, 0) as ae_ramped_target
    from {{ source('google_sheets', 'subregion_revenue_targets_2025') }}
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
