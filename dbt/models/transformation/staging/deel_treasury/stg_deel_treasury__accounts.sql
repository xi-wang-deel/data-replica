-- stg_deel_treasury__accounts.sql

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
        id as financial_account_id,
        deellegalentityid as treasury_legal_entity_id,
        currencyid as currency_id,
        financialinstitutionid as financial_institution_id,
        netsuiteaccountid as netsuite_account_id,
        master_financial_account_id,
        -- Strings
        accountuse as account_use,
        accounttype as account_type,
        accountstatus as account_status,
        name,
        -- Numerics
        iban,
        swift,
        accountnumber as account_number,
        routingnumber as routing_number,
        -- Booleans
        -- Dates
        -- Timestamps
        openingdate as opening_date,
        closing_date,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at
    from {{ source('deel_treasury', 'financial_accounts') }}
    where
        not _fivetran_deleted
        and deletedat is null
)

select *
from final
