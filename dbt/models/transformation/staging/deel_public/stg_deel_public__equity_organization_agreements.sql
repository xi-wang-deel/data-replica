-- stg_deel_public__equity_organization_agreements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as equity_organization_agreement_id,
        public_id,
        organization_id,
        file_id,

        -- Strings
        type,
        status,
        created_as_type,
        exhibit_letter,
        section_number,

        -- Numbers
        price_per_eor,

        -- Timestamps
        created_at,
        updated_at,
        signed_at,
        date_of_msa

    from {{ source('deel_public', 'equity_organization_agreements') }}
    where
        _fivetran_deleted = false
)

select *
from final
