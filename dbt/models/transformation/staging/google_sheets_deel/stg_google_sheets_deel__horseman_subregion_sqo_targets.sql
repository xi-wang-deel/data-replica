-- stg_google_sheets_deel__horseman_subregion_sqo_targets.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- Timestamps
        to_date(month) as target_month,
        -- Strings
        region,
        sub_region as subregion,
        segment,
        horseman as qualifying_source_category,
        product,
        -- Numerics
        sqo_target,
        mrr_target
    from --raw.google_sheets.horseman_subregion_sqo_targets
        {{ source('google_sheets', 'horseman_subregion_sqo_targets') }}
    where plan_version = '2024-05-01'
)

select *
from final
