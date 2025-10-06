-- stg_deel_public__equity_onboarding_trackers.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['o.id', 'f.value:"contractId"']) }} as unique_key,
        o.id as equity_onboarding_tracker_id,
        o.created_by as created_by_profile_id,
        o.organization_id,
        f.value:"contractId"::string as contract_id,

        -- Strings
        o.status,
        o.current_step,
        f.value:"complexity"::string as complexity_level,

        -- Timestamps
        o.created_at,
        o.updated_at,
        o.call_scheduled as call_scheduled_at,

        -- Semi-structured
        o.selected_workers,
        o.selected_signatories

    from {{ source('deel_public', 'equity_onboarding_trackers') }} as o,
        lateral flatten(input => o.selected_workers) as f
    where
        o._fivetran_deleted = false
        and o.deleted_at is null
)

select *
from final
