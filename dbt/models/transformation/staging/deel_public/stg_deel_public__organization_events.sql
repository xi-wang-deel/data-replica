{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    id as event_id,
    organization_id,
    payload['current']::string as onboarding_step,
    payload['completedById']::integer as onboarding_step_completed_by_profile_id,
    payload,
    created_at,
    type as event_type,
    _fivetran_deleted,
    _fivetran_synced,
    profile_id
from {{ source('deel_public', 'organization_events') }}
where _fivetran_deleted = false