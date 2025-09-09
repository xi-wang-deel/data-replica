-- stg_hofy_s3__inspections.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_inspections') }}

),

final as (

    select
        "activation_lock_removal_status" as activation_lock_removal_status,
        "activation_lock_removal_status_updated_at" as activation_lock_removal_status_updated_at,
        "assignment_id" as assignment_id,
        "completed_at" as completed_at,
        "damage_note" as damage_note,
        "damaged_parts" as damaged_parts,
        "damaged_parts_note" as damaged_parts_note,
        "device_check_status" as device_check_status,
        "device_check_status_updated_at" as device_check_status_updated_at,
        "grade" as grade,
        "id" as id,
        "in_progress_at" as in_progress_at,
        "is_latest_item_grading" as is_latest_item_grading,
        "is_missing_original_packaging" as is_missing_original_packaging,
        "item_id" as item_id,
        "missing_parts" as missing_parts,
        "missing_parts_note" as missing_parts_note,
        "org_mdm_removal_status" as org_mdm_removal_status,
        "org_mdm_removal_status_updated_at" as org_mdm_removal_status_updated_at,
        "pending_at" as pending_at,
        "public_id" as public_id,
        "status" as status,
        "status_updated_at" as status_updated_at,
        "user_account_removal_status" as user_account_removal_status,
        "user_account_removal_status_updated_at" as user_account_removal_status_updated_at,
        "pin_lock_removal_status" as pin_lock_removal_status

    from source

)

select * from final
