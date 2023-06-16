-- stg_deel_public__shield_msa_data.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}
-- To Do: Once refactored snapshot is ready, update staging file to pull refactored columns and refactored snapshot data.
-- To Do: Add .yaml file, documentation and testing

with final as (
    select
        -- IDs
        id as shield_msa_datum_id,
        contractid as contract_id,


        -- Strings
        renewalterm as renewal_term,
        interestratecalculationtype as interest_rate_calculation_type,
        initialterm as initial_term,

        -- Numerics
        interestrate as interest_rate,

        -- Booleans

        -- Dates

        -- Timestamps
        nextrenewalat as next_renewal_at,
        updatedat as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'shieldmsadata') }}
    where _fivetran_deleted = false
)

select *
from final
