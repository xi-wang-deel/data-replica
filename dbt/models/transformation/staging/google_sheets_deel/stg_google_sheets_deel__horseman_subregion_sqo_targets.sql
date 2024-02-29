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
        horseman,
        -- Numerics
        sqo_target
    from --raw.google_sheets.horseman_subregion_sqo_targets
        {{ source('google_sheets', 'horseman_subregion_sqo_targets') }}
)

select *
from final
