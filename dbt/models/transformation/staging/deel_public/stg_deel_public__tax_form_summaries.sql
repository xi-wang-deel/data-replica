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
        try_to_number(yearly_tax_amount_usd::varchar) as yearly_tax_amount_usd,
        try_to_number(extra_amount_usd::varchar) as extra_amount_usd,

        -- Booleans
        is_1099_required,
        is_shielded,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        contracts

    from {{ source('deel_public_stream', 'tax_form_summaries') }}
    where "_meta/op" != 'd'
)

select *
from final
