{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    -- IDs
    shield_msa_datum_id,
    contract_id,


    -- Strings
    renewal_term,
    interest_rate_calculation_type,
    initial_term,

    -- Numerics
    interest_rate,

    -- Booleans

    -- Dates

    -- Timestamps
    next_renewal_at,
    updated_at

    -- Semi-structured data

from {{ active_snapshot('shield_msa_data_snapshot') }}
