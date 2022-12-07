{{
  config(
    materialized = 'view',
    schema = 'deel_shield',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as shield_sow_id,
    documentfileid as document_file_id,
    removeuserid as remove_user_id,
    shieldmsadatumid as shield_msa_datum_id,

    -- Strings
    platformfeetype as platform_fee_type,
    deletereason as delete_reason,
    deposit_fee_type,

    -- Numerics
    consultingfee as consulting_fee,
    depositfee as deposit_fee,
    platformfee as platform_fee,
    additionalfee as additional_fee,
    setupfee as setup_fee,
    minimum_deposit_fee,
    minimum_platform_fee,

    -- Booleans

    -- Dates

    -- Timestamps
    createdat as sow_created_at,
    effectivedate as sow_effective_date,
    updatedat as updated_at,
    deletedat as deleted_at

    -- Semi-structured data

from {{ active_snapshot('shield_sows_snapshot') }}