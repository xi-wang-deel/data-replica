-- stg_google_sheets_deel__paid_channels_targets.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- Timestamps
        {{ dbt_utils.generate_surrogate_key(['to_date(month)','region_tier','channel'] ) }} as unique_key,
        to_date(month) as target_month,
        -- Strings
        region_tier,
        channel,
        -- Numerics
        spend_budget,
        demo_occurred_target,
        download_target,
        sqo_target
    from -- raw.google_sheets.paid_channels_budget_target
        {{ source('google_sheets', 'paid_channels_budget_target') }}
    where
        month is not null
        and region_tier is not null
        and channel is not null
)

select *
from final
