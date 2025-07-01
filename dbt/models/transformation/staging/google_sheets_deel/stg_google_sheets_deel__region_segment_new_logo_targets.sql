-- stg_google_sheets_deel__region_segment_new_logo_targets.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['to_date(month)', 'region', 'subregion', 'segment', 'metric']) }} as unique_key,
        -- Timestamps
        to_date(month) as target_month,
        -- Strings
        region,
        subregion as sub_region,
        segment,
        metric,
        -- Numerics
        coalesce(try_to_numeric(target), 0) as target
    from
        {{ source('google_sheets_inhouse_ingestion', 'region_segment_new_logo_targets') }}
)

select *
from final
