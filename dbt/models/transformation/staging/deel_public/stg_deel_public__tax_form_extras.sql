-- stg_deel_public__tax_form_extras.sql

{{
    config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
    )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['taxyear', 'legalentityid','contractorid']) }} as tax_form_extras_id,
        legalentityid as legal_entity_id,
        contractorid as contractor_id,
        taxyear as tax_year,
        try_to_number(extra::varchar) as tax_form_extra,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at
    from {{ source('deel_public_stream', 'taxformextras') }}
    where "_meta/op" != 'd'
)

select *
from final
