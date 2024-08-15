-- stg_deel_payroll_processing_api__sub_ledger_account

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_processing_api',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as sub_ledger_account_id,
        accountid as account_id,
        legalentityid as legal_entity_id,

        -- Strings
        status,
        statusreason['error_code']::string as error_code,
        statusreason['error_description']::string as error_description,
        statusreason['error_description_details']::string as error_description_details

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ source('deel_payroll_processing_api', 'sub_ledger_account') }}
    where _fivetran_deleted = false
)

select *
from final
