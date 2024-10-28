-- stg_google_sheets_deel__paid_channels_subregion_sqo_targets.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['month',
                                'subregion'
                                ]
                                ) }} as unique_key,

        -- Timestamps
        to_date(month) as target_month,

        -- Strings
        subregion,

        -- Numerics
        sqos as sqo_target

    from {{ source('google_sheets', 'paid_channels_subregion_sqo_target') }}
)

select *
from final
