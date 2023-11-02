-- stg_deel_public__organization_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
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
    where
        _fivetran_deleted = false
        and {{ filter_out_test_org_id('organization_id') }}
)

select *
from final
