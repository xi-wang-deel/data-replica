-- stg_deel_public__g2n_report_items_variance_automated_explanations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as g2n_item_variance_automated_explanation_id,
        variance_id,
        reason_id,

        -- Strings

        -- Numerics
        confidence,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _fivetran_synced::timestamp_ntz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'g2n_report_items_variance_automated_explanations') }}
    where _fivetran_deleted = false
)

select *
from final
