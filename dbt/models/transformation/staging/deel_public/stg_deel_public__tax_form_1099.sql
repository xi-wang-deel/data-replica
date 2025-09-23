-- stg_deel_public__tax_form_1099.sql

{{
    config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
    )
}}

with final as (
    select
        -- IDs
        id as tax_form_1099_id,
        taxformid as tax_form_id,
        formid as form_id,

        -- Strings
        taxyear as tax_year,
        status as tax_form_status,

        -- Numerics

        -- Booleans

        -- Timestamps
        submittedat::timestamp_tz as submitted_at,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,

        -- Semi Structured Data
        data

    from {{ source('deel_public_stream', 'taxform1099s') }}
    where "_meta/op" != 'd'
)

select *
from final
