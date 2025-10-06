-- stg_deel_engage__goals

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'goal_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as goal_id,
        legacy_parent_goal_id,
        company_id,
        created_by_company_user_id,
        visibility_id,
        goal_type_id,
        approved_by_company_user_id,
        rejected_by_company_user_id,
        marked_as_pending_by_company_user_id,

        -- Strings
        title as goal_title,
        path as goal_path,

        -- Booleans
        should_sub_goals_inherit_visibility,

        -- Semi-structured data
        -- pop the last element of the array to get the linked goals
        -- since the last element is the current goal_id
        array_slice(strtok_to_array(path, '.'), 0, array_size(strtok_to_array(path, '.')) - 1) as linked_goals,

        -- Numbers
        array_size(linked_goals) as count_linked_goals,

        -- Timestamps
        starts_at,
        due_at,
        deleted_at,
        created_at,
        updated_at,
        approved_at,
        rejected_at,
        marked_as_pending_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'goals') }}
    where
        _fivetran_deleted = false
)

select *
from final
