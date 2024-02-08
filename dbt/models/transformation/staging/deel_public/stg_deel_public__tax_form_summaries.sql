-- stg_deel_public__tax_form_summaries.sql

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
        id as tax_form_summary_id,
        tax_form_id,
        legal_entity_id,
        contractor_id,

        -- Strings
        required_tax_form,
        status,

        -- Numerics
        year,
        yearly_tax_amount_usd,
        extra_amount_usd,

        -- Booleans
        is_1099_required,
        is_shielded,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        contracts

    from {{ source('deel_public', 'tax_form_summaries') }}
    where _fivetran_deleted = false
)

select *
from final
