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
        clientid as client_id,
        legalentityid as legal_entity_id,
        contractorid as contractor_id,
        teamid as team_id,
        contractid as contract_id,

        -- Strings
        extra as tax_form_extra,
        type as tax_form_type,


        -- Numerics

        -- Booleans

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        submittedat as submitted_at,
        deletedat as deleted_at,

        -- Semi Structured Data
        data

    from {{ source('deel_public', 'taxforms') }}
    where _fivetran_deleted = false
)

select *
from final
