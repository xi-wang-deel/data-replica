{{
  config(
    materialized = 'table',
    unique_key = 'msa_contract_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_shield',
    tags = ['hourly']
  )
}}


select
        msa_contract_id,
        shield_sow_id,
        msa_data_id,
        document_file_id,
        remove_user_id,
        shield_msa_datum_id,



        -- Strings
        platform_fee_type,
        delete_reason,
        deposit_fee_type,
        renewal_term,
        interest_rate_calculation_type,
        initial_term,

        -- Numerics
        interest_rate,
        consulting_fee,
        deposit_fee,
        platform_fee,
        additional_fee,
        setup_fee,
        minimum_deposit_fee,
        minimum_platform_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        next_renewal_at,
        sow_created_at,
        sow_effective_date,
        deleted_at

        -- Semi-structured data
from {{ ref('int_shield_msa') }}