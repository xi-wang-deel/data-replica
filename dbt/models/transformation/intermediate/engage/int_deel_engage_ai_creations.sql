-- int_deel_engage_ai_creations

{{ config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'ai_creation_id',
    tags = ['daily', 'engage']
) }}

with final as (
    select
        -- Primary Key
        ac.ai_creation_id,

        -- IDs
        ac.ai_creatable_id,
        ac.ai_creatable_engage_id,
        ac.ai_creation_request_id,
        acr.requested_by_hris_organization_user_id,
        acr.follow_up_to_ai_creation_request_id,
        acr.organization_id,
        acr.ai_action_id,

        -- Strings
        ac.ai_creatable_type,
        acr.ai_creatable_type as ai_creatable_request_type,
        ac.status_slug,

        -- Timestamps
        ac.created_at as ai_creation_created_at,
        ac.updated_at as ai_creation_updated_at,
        acr.created_at as ai_creation_request_created_at

    from {{ ref('stg_deel_hr_suite__ai_creations') }} as ac
        left join {{ ref('stg_deel_hr_suite__ai_creation_requests') }} as acr
            on
                ac.ai_creation_request_id = acr.ai_creation_request_id
                and acr.status_slug = 'COMPLETED'

)

select *
from final
