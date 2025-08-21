-- stg_google_sheets_deel__braze_campaign_sqo_projections.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['campaign_id', 'month']) }} as unique_key,
        campaign_id,

        -- Strings
        lower(campaign_name) as campaign_name,

        -- Numerics
        coalesce(sqo_projection::float, 0) as sqo_projection,

        -- Dates
        to_date(month) as projection_month

    from {{ source('google_sheets_inhouse_ingestion', 'braze_campaign_projections') }}
)

select * from final
