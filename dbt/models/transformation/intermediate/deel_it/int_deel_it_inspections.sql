-- int_deel_it_inspections

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_inspections as (

    select
        id,
        item_id,
        public_id,
        assignment_id,
        status,
        status_updated_at,
        grade,
        damage_note,
        damaged_parts,
        damaged_parts_note,
        missing_parts,
        missing_parts_note,
        is_missing_original_packaging,
        device_check_status,
        device_check_status_updated_at,
        warehouse_id,
        pin_lock_removal_status
    from {{ ref('stg_deel_it_public__inspections') }}

),

items as (

    select
        id,
        public_id
    from {{ ref('stg_deel_it_public__items') }}

),

assignments as (

    select
        id,
        public_id
    from {{ ref('stg_deel_it_public__assignments') }}

),

_latest_item_grading as (

    select
        id as inspection_id,
        item_id,
        row_number() over (
            partition by item_id
            order by status_updated_at desc
        ) as item_grading_seq_desc
    from raw_inspections
    where
        grade is not null
        and status = 'completed'

),

latest_item_grading as (

    select
        item_id,
        inspection_id as latest_inspection_id
    from _latest_item_grading
    where item_grading_seq_desc = 1

),

updates as (

    select
        id,
        status,
        updated_at,
        inspection_id
    from {{ ref('stg_deel_it_public__inspection_status_updates') }}

),

activation_lock as (

    select
        inspection_id,
        status as activation_lock_removal_status,
        updated_at as activation_lock_removal_status_updated_at
    from {{ ref('stg_deel_it_public__inspection_activation_lock_removal_status_updates') }}
    where idx_inspection_update_desc = 1

),

org_mdm_removal as (

    select
        inspection_id,
        status as org_mdm_removal_status,
        updated_at as org_mdm_removal_status_updated_at
    from {{ ref('stg_deel_it_public__inspection_org_mdm_removal_status_updates') }}
    where idx_inspection_update_desc = 1

),

user_account_removal as (

    select
        inspection_id,
        status as user_account_removal_status,
        updated_at as user_account_removal_status_updated_at
    from {{ ref('stg_deel_it_public__inspection_user_account_removal_status_updates') }}
    where idx_inspection_update_desc = 1

),

warehouses as (

    select
        warehouse_id,
        warehouse_name,
        warehouse_country_name
    from {{ ref('int_deel_it_warehouses') }}

),

final as (

    select
        -- IDs
        raw_inspections.id,
        raw_inspections.item_id,
        raw_inspections.public_id,
        items.public_id as item_public_id,
        raw_inspections.assignment_id,
        assignments.public_id as assignment_public_id,
        raw_inspections.warehouse_id,
        -- Strings
        raw_inspections.status,
        raw_inspections.grade,
        raw_inspections.damage_note,
        raw_inspections.damaged_parts,
        raw_inspections.damaged_parts_note,
        raw_inspections.missing_parts,
        raw_inspections.missing_parts_note,
        raw_inspections.device_check_status,
        raw_inspections.pin_lock_removal_status,
        activation_lock.activation_lock_removal_status,
        org_mdm_removal.org_mdm_removal_status,
        user_account_removal.user_account_removal_status,
        warehouses.warehouse_name,
        warehouses.warehouse_country_name,

        -- Booleans
        raw_inspections.grade = 'new' as is_new_item,
        raw_inspections.is_missing_original_packaging,
        (
            raw_inspections.id
            = latest_item_grading.latest_inspection_id
        ) as is_latest_item_grading,

        -- Dates
        cast(completed_updates.updated_at as date) as completed_date,

        -- Timestamps
        raw_inspections.status_updated_at,
        pending_updates.updated_at as pending_at,
        in_progress_updates.updated_at as in_progress_at,
        completed_updates.updated_at as completed_at,
        raw_inspections.device_check_status_updated_at,
        activation_lock.activation_lock_removal_status_updated_at,
        org_mdm_removal.org_mdm_removal_status_updated_at,
        user_account_removal.user_account_removal_status_updated_at

    from raw_inspections
        left join items
            on raw_inspections.item_id = items.id
        left join assignments
            on raw_inspections.assignment_id = assignments.id
        left join latest_item_grading
            on raw_inspections.item_id = latest_item_grading.item_id
        left join updates as pending_updates
            on
                raw_inspections.id = pending_updates.inspection_id
                and pending_updates.status = 'pending'
        left join updates as in_progress_updates
            on
                raw_inspections.id = in_progress_updates.inspection_id
                and in_progress_updates.status = 'in_progress'
        left join updates as completed_updates
            on
                raw_inspections.id = completed_updates.inspection_id
                and completed_updates.status = 'completed'
        left join activation_lock
            on raw_inspections.id = activation_lock.inspection_id
        left join org_mdm_removal
            on raw_inspections.id = org_mdm_removal.inspection_id
        left join user_account_removal
            on raw_inspections.id = user_account_removal.inspection_id
        left join warehouses
            on raw_inspections.warehouse_id = warehouses.warehouse_id

)

select * from final
