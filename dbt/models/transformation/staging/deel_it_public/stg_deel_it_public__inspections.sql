-- stg_deel_it_public__inspections

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        item_id,
        concat('INS-', upper(LEFT(id::varchar, 8))) as public_id,
        shipment_id,
        assignment_id,
        warehouse_id,
        hofy_warehouse_bin_id,
        status,
        grade,
        damage_note,
        damaged_parts,
        damaged_parts_note,
        missing_parts,
        missing_parts_note,
        device_check_status,
        org_mdm_removal_status,
        pin_lock_removal_status,
        user_account_removal_status,
        activation_lock_removal_status,
        is_missing_original_packaging,
        status_updated_at,
        device_check_status_updated_at

    from {{ source('deelit_public_stream', 'inspections') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
