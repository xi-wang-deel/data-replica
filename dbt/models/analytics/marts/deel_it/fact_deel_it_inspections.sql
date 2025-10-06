-- fact_deel_it_inspections.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with final as (

    select

        -- ids
        assignment_id,
        id,
        item_id,
        public_id,

        -- strings
        damage_note,
        damaged_parts,
        damaged_parts_note,
        device_check_status,
        grade,
        missing_parts,
        missing_parts_note,
        org_mdm_removal_status,
        status,
        activation_lock_removal_status,
        user_account_removal_status,
        pin_lock_removal_status,

        -- numerics

        -- booleans
        is_latest_item_grading,
        is_missing_original_packaging,

        -- dates
        activation_lock_removal_status_updated_at,
        completed_at,
        device_check_status_updated_at,
        in_progress_at,
        org_mdm_removal_status_updated_at,
        pending_at,
        status_updated_at,
        user_account_removal_status_updated_at

    from {{ ref('int_deel_it_inspections') }}

)

select * from final
