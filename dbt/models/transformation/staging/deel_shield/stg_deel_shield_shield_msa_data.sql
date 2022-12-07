{{
  config(
    materialized = 'view',
    schema = 'deel_shield',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as msa_data_id,
    contractid as msa_contract_id,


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

from {{ active_snapshot('shield_msa_data_snapshot') }}