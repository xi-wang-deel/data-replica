-- dim_deel_engage_completions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

-- Get the latest completion record per ID
with latest_completions as (
    select
        completion_id,
        completable_id,
        completion_by_hris_organization_user_id,
        forced_completion_by_hris_organization_user_id,
        completable_type_slug as completable_type,
        percentage,
        created_at,
        updated_at
    from {{ ref('stg_deel_hr_suite__completions') }}
    qualify row_number() over (partition by completion_id order by updated_at desc) = 1
),

-- Identify the latest non-Deel Academy (org ID 203491) organization for each user
latest_real_organizations_per_user as (
    select
        user_id,
        organization_id as real_user_organization_id
    from {{ ref('stg_deel_public__hris_organization_users') }}
    where organization_id != 203491
    qualify row_number() over (partition by user_id order by created_at desc) = 1
),

-- Get the primary HRIS profile info for each completer
completer_profile_info as (
    select
        lc.*,
        c.user_id,
        c.organization_id as user_primary_organization_id
    from latest_completions as lc
        left join {{ ref('stg_deel_public__hris_organization_users') }} as c
            on lc.completion_by_hris_organization_user_id = c.hris_organization_user_id
),

-- Final selection with the corrected organization ID
final as (
    select
        cpi.completion_id,
        cpi.completable_id,
        cpi.completion_by_hris_organization_user_id,
        cpi.forced_completion_by_hris_organization_user_id,
        cpi.completable_type,
        cpi.percentage,
        cpi.created_at,
        cpi.updated_at,
        -- Correct organization_id for Deel Academy profiles
        iff(
            cpi.user_primary_organization_id = 203491,
            coalesce(lro.real_user_organization_id, cpi.user_primary_organization_id), -- value_if_true
            cpi.user_primary_organization_id -- value_if_false
        ) as user_organization_id
    from completer_profile_info as cpi
        left join latest_real_organizations_per_user as lro
            on cpi.user_id = lro.user_id
)

select * from final
