-- stg_google_sheets_deel__paid_channels_targets

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with raw as (
    select
        -- Timestamps
        to_date(month) as target_month,

        -- Strings
        region_tier,
        channel,
        primary_product as primary_product_code,

        -- Numerics
        nullif(spend_budget, '')::number as spend_budget,
        nullif(demo_occurred_target, '')::number as demo_occurred_target,
        nullif(download_target, '')::number as download_target,
        nullif(sqo_target, '')::float as sqo_target,
        nullif(srl_target, '')::float as srl_target

    from {{ source('google_sheets_inhouse_ingestion', 'paid_channels_budget_target') }}
    where
        month is not null
        and region_tier is not null
        and channel is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['target_month','region_tier','channel', 'primary_product_code'] ) }} as unique_key,
        *
    from raw
)

select * from final
