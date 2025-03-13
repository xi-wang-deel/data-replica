-- stg_deel_public__tax_data.sql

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
        id as tax_data_id,
        profile_id,
        contract_id,

        -- Strings
        type as tax_data_type,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi Structured Data
        data

    from {{ source('deel_public', 'tax_data') }}
    where _fivetran_deleted = false
)

select *
from final
