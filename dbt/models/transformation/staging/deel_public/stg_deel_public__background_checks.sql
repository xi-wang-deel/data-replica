-- stg_deel_public__background_checks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as background_check_id,
        contract_oid,
        applicant_id,
        background_check_account_id,
        organization_id,
        invoicing_legal_entity_id,

        -- Strings
        status,
        application_url,
        candidate_country,
        requested_check,

        -- Numerics
        -- Booleans

        -- Timestamps
        created_at,
        updated_at

        -- Semi Structured Data

    from {{ source('deel_public', 'background_checks') }}
    where _fivetran_deleted = false
)

select *
from final
