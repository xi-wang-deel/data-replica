-- stg_google_sheets_deel__horseman_subregion_sqo_targets.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['to_date(month)', 'sub_region', 'segment', 'horseman', 'product']) }} as unique_key,
        -- Timestamps
        to_date(month) as target_month,
        -- Strings
        region,
        sub_region as subregion,
        segment,
        horseman as qualifying_source_category,
        case
            when horseman in ('Inbound Marketing Direct', 'Inbound Product')
                then 'Marketing'
            when horseman = 'Outbound AE'
                then 'AE'
            when
                horseman in (
                    'Outbound SDR', 'Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo',
                    'Inbound Partner Influenced'
                )
                then 'SDR'
            when horseman = 'Inbound Partner'
                then 'Partner'
            else 'Other'
        end as qualifying_horseman,
        product,
        -- Numerics
        sqo_target,
        mrr_target
    from --raw.google_sheets.horseman_subregion_sqo_targets
        {{ source('google_sheets', 'horseman_subregion_sqo_targets') }}
    where plan_version = '2024-08-01'
)

select *
from final
