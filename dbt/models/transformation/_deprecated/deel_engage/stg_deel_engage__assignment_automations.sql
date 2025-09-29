-- stg_deel_engage__assignment_automations

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'assignment_automation_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as assignment_automation_id,
        assignment_automatable_id,
        automation_trigger_id,
        created_by_company_user_id,

        -- Strings
        assignment_automatable_type,

        -- Booleans
        is_active,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'assignment_automations') }}
    where
        _fivetran_deleted = false
)

select *
from final
