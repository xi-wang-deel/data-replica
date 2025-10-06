-- stg_deel_public__g2n_report_items_variance_reasons.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as g2n_report_item_variance_reason_id,

        -- Strings
        title,
        country,
        default_note,

        -- Numerics

        -- Booleans
        active as is_active,
        requires_custom_note,

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'g2n_report_items_variance_reasons') }}
    where _fivetran_deleted = false
)

select *
from final
