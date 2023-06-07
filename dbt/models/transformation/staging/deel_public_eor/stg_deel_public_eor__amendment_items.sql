{{ config(
    materialized = "view",
    schema = "deel_public",
    tags = ['hourly', 'eor']
) }}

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
    created_at


from {{ source('deel_public','eor_sow_amendment_items') }}
where _fivetran_deleted = false
