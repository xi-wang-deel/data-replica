-- stg_deel_treasury__external_accounts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as external_financial_account_id,
        externallegalentityid as external_legal_entity_id,
        -- Strings
        name,
        -- Numerics
        swift,
        accountnumber as account_number,
        iban,
        -- Booleans
        -- Dates
        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_treasury', 'external_financial_accounts') }}
    where not _fivetran_deleted
)

select *
from final
