-- int_deel_it_item_latest_grading

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        item_id,
        status as latest_inspection_status,
        pending_at as latest_inspection_pending_at,
        in_progress_at as latest_inspection_in_progress_at,
        completed_at as latest_inspection_completed_at,
        grade as latest_inspection_item_grade,
        damage_note as latest_inspection_damage_note,
        damaged_parts as latest_inspection_damaged_parts,
        damaged_parts_note as latest_inspection_damaged_parts_note,
        missing_parts as latest_inspection_missing_parts,
        missing_parts_note as latest_inspection_missing_parts_note,
        is_missing_original_packaging as latest_inspection_is_missing_original_packaging,
        device_check_status as latest_inspection_device_check_status,
        device_check_status_updated_at as latest_inspection_device_check_status_updated_at,
        activation_lock_removal_status as latest_inspection_activation_lock_removal_status,
        activation_lock_removal_status_updated_at as latest_inspection_activation_lock_removal_status_updated_at,
        org_mdm_removal_status as latest_inspection_org_mdm_removal_status,
        org_mdm_removal_status_updated_at as latest_inspection_org_mdm_removal_status_updated_at,
        user_account_removal_status as latest_inspection_user_account_removal_status,
        user_account_removal_status_updated_at as latest_inspection_user_account_removal_status_updated_at
    from {{ ref('int_deel_it_inspections') }}
    where is_latest_item_grading

)

select *
from final
