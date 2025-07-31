-- dim_equity_onboarding_tracker.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}


with final as (
    select
        -- IDs
        e.unique_key,
        e.equity_onboarding_tracker_id,
        e.created_by_profile_id,
        e.organization_id,
        e.contract_id,

        -- Strings
        e.status,
        e.current_step,
        e.complexity_level,
        egp.onboarding_source,
        egp.onboarding_status,

        -- Booleans
        coalesce(p.hris_profile_id is not null, false) as is_eor_onboarded,

        -- Timestamps
        e.created_at,
        e.updated_at,
        e.call_scheduled_at,
        egp.created_at as equity_grant_profile_created_at,

        -- Semi-structured
        e.selected_workers,
        e.selected_signatories

    from {{ ref('stg_deel_public__equity_onboarding_trackers') }} as e
        left join {{ ref('stg_deel_public__contract') }} as c
            on e.contract_id = c.contract_id
        left join {{ ref('int_hris_profiles') }} as p
            on
                c.hris_profile_id = p.hris_profile_id
                and p.is_hris_profile_eor_equity_enabled
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on egp.contract_id = c.contract_id

)

select *
from final
