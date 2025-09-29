-- stg_deel_engage__feedback_cycle_tasks

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'feedback_cycle_task_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as feedback_cycle_task_id,
        company_user_id,
        feedback_cycle_company_user_id,

        -- Strings
        -- converting camelCase to snake_case
        {{ convert_pascal_to_snake_case('type') }} as feedback_cycle_task_type,

        -- Timestamps
        _fivetran_synced
        starts_at,
        ends_at,
        created_at,
        updated_at,

    from {{ source('zavvy_public', 'feedback_cycle_tasks') }}
    where
        _fivetran_deleted = false
)

select * from final
