{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}
-- To Do: Once refactored snapshot is ready, update staging file to pull refactored columns and refactored snapshot data.
-- To Do: Add .yaml file, documentation and testing
select
    -- IDs
    shield_sow_id,
    document_file_id,
    remover_user_id,
    shield_msa_datum_id,

    -- Strings
    platform_fee_type,
    deleted_reason,
    deposit_fee_type,

    -- Numerics
    consulting_fee,
    deposit_fee,
    platform_fee,
    additional_fee,
    setup_fee,

    -- Booleans

    -- Dates

    -- Timestamps
    created_at as sow_created_at,
    effective_at as sow_effective_at,
    updated_at

    -- Semi-structured data

from {{ active_snapshot('shield_sows_snapshot') }}
