-- stg_deel_public_eor__amendment_items.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly', 'eor']
) }}


with final as (
    select

        -- IDs
        id as item_id,
        eor_sow_id,

        -- Strings
        amended_item,
        previous_value,
        new_value,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at

    from {{ source('deel_public_stream','eor_sow_amendment_items') }}
    where "_meta/op" != 'd'
)

select *
from final
