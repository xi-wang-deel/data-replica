-- int_organization_onboarding_steps.sql

{{
  config(
    materialized = 'table',
    schema = 'product',
    tags = ['hourly']
  )
}}

-- organization onboarding steps
{% set steps = dbt_utils.get_column_values(
        table=ref('stg_deel_public__organization_events'),
        column='onboarding_step'
) %}

with org_events as (
    select distinct -- removing duplicated events with the same timestamp, only difference in the miliseconds
        organization_id,
        onboarding_step,
        case
            when onboarding_step = 'FIRST_USER_VERIFIED' then 'USER_VERIFIED'
            when onboarding_step = 'FIRST_PROFILE_COMPLETED' then 'PROFILE_COMPLETED'
            else onboarding_step
        end as current_step,
        date_trunc(second, created_at)::timestamp as created_at_without_milliseconds, -- to clean duplicated events with only a few miliseconds apart
        onboarding_step_completed_by_profile_id
    from {{ ref('stg_deel_public__organization_events') }}
    where
        event_type = 'ONBOARDING_STEP_COMPLETED'
        and onboarding_step in ('{{ steps | map('upper') | join("','") }}')
    -- as we have more than one event for the same onboarding step per org, we are getting only its first record
    qualify
        first_value(created_at_without_milliseconds)
            over (partition by organization_id, current_step order by organization_id, current_step, created_at)
        = created_at_without_milliseconds
),

final as (
    select
        oe.organization_id,
        dor.created_at as created_date,
        ios.cs_customer_tier,
        oe.current_step,
        oe.onboarding_step,
        oe.created_at_without_milliseconds as current_step_completed_datetime,
        oe.onboarding_step_completed_by_profile_id,
        case
            when oe.current_step = 'FIRST_TEAM_CREATED' then 1
            when oe.current_step = 'USER_VERIFIED' then 2
            when oe.current_step = 'PROFILE_COMPLETED' then 3
            when oe.current_step = 'PROVIDE_YOUR_COMPANY_DETAILS' then 4
            when oe.current_step = 'CREATE_A_CONTRACT' then 5
            when oe.current_step = 'SET_UP_A_PAYMENT_METHOD' then 6
            when oe.current_step = 'ONBOARDING_COMPLETED' then 7
            when oe.current_step = '' then 7
        end as funnel_steps_number,
        case
            when oe.current_step in ('FIRST_TEAM_CREATED', 'USER_VERIFIED', 'PROFILE_COMPLETED') then 'signup_step'
            when
                oe.current_step in ('PROVIDE_YOUR_COMPANY_DETAILS', 'CREATE_A_CONTRACT', 'SET_UP_A_PAYMENT_METHOD', 'ONBOARDING_COMPLETED')
                then 'onboarding_step'
        end as signup_or_onboarding_step
    from org_events as oe
        left join {{ ref('base_organization') }} as dor
            on oe.organization_id = dor.organization_id
        left join {{ ref('int_organization_salesforce') }} as ios
            on oe.organization_id = ios.organization_id
)

select * from final
