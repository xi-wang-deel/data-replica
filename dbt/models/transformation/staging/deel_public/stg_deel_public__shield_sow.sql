--  stg_deel_public__shield_sow.sql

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
        id as shield_sow_id,
        documentfileid as document_file_id,
        removeruserid as remover_user_id,
        shieldmsadatumid as shield_msa_datum_id,

        -- Strings
        platformfeetype as platform_fee_type,
        deletereason as deleted_reason,
        deposit_fee_type,

        -- Numerics
        consultingfee as consulting_fee,
        depositfee as deposit_fee,
        platformfee as platform_fee,
        additionalfee as additional_fee,
        setupfee as setup_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        createdat as sow_created_at,
        effectivedate as sow_effective_at,
        updatedat as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'shieldsows') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final
