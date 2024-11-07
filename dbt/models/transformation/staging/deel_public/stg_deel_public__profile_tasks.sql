-- stg_deel_public__profile_tasks

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['created_at', 'type', 'organization_id', 'profile_id', 'dismissed']) }} as profile_task_id,
        profile_id,
        data['legalEntity']['id']::varchar as legal_entity_id,
        organization_id,
        -- Strings
        type,
        -- Booleans
        dismissed,
        -- Integers
        -- Timestamps
        created_at,
        expires_at,
        due_date

    from {{ source('deel_public', 'profile_tasks') }}
    where _fivetran_deleted = false
)

select *
from final
