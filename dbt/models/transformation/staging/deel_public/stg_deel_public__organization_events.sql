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
        -- this is a workaround to update the json payload field
        -- by overwriting the product field with the correct string
        -- since the deel_engage field actually represents the deel_plugins product
        iff(
            payload['product']::string = 'DEEL_ENGAGE',
            object_insert(payload, 'product', 'DEEL_PLUGINS', true),
            payload
        )::variant as payload,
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
