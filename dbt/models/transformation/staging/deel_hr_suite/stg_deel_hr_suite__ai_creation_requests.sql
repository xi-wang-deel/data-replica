-- stg_deel_hr_suite__ai_creation_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    unique_key = 'ai_creation_request_id',
    tags = ['daily', 'deel_hr_suite', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as ai_creation_request_id,
        organization_id,
        requested_by_hris_organization_user_id,
        follow_up_to_ai_creation_request_id,
        ai_action_id,

        -- Strings
        ai_creatable_type,
        status_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data
        creation_settings as creation_settings_json

    from {{ source('deel_hr_suite', 'ai_creation_requests') }}
    where
        _fivetran_deleted = false
)

select *
from final
