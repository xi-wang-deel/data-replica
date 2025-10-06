-- stg_deel_public__tax_forms.sql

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
        id as tax_form_id,
        null::number as client_id,
        legalentityid as legal_entity_id,
        contractorid as contractor_id,
        null::number as team_id,
        null::number as contract_id,

        -- Strings
        null::number as tax_form_extra,
        type as tax_form_type,


        -- Numerics

        -- Booleans

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        submittedat::timestamp_tz as submitted_at,
        deletedat::timestamp_tz as deleted_at,

        -- Semi Structured Data
        data

    from {{ source('deel_public_stream', 'taxforms') }}
    where "_meta/op" != 'd'
)

select *
from final
