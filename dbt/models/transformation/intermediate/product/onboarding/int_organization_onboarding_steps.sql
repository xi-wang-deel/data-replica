-- int_organization_onboarding_steps.sql

{{
  config(
    materialized = 'table',
    schema = 'product',
    tags = ['hourly']
  )
}}

{% set onboarding_steps = [
    'PROVIDE_YOUR_COMPANY_DETAILS',
    'CREATE_A_CONTRACT',
    'SET_UP_A_PAYMENT_METHOD',
    'ONBOARDING_COMPLETED',
    'LINK_SERVICES',
    'VERIFY_YOUR_IDENTITY',
    'UPLOAD_COMPLIANCE_DOCUMENTS',
    'SET_A_WITHDRAWAL_METHOD',
    'CREATE_TIME_OFF_POLICY',
    'SIGN_YOUR_CONTRACT'

] %}

{% set signup_steps = [
    'FIRST_TEAM_CREATED',
    'FIRST_USER_VERIFIED',
    'FIRST_PROFILE_COMPLETED',
    'CONFIGURE_YOUR_ORGANIZATION',
    'FIRST_PERSONAL_DETAILS_COMPLETED',
    'SUBMIT_ADDITIONAL_DETAILS'
] %}



with org_events as (
    -- removing duplicated events with the same timestamp, only difference in the miliseconds
    select distinct
        organization_id,
        onboarding_step as current_step,
        -- to clean duplicated events with only a few miliseconds apart
        date_trunc(second, created_at)::timestamp as created_at_without_milliseconds,
        onboarding_step_completed_by_profile_id
    from {{ ref('stg_deel_public__organization_events') }}
    where lower(event_type) = 'onboarding_step_completed'
    -- as we have more than one event for the same onboarding step per org, we are getting only its first record
    qualify
        first_value(created_at_without_milliseconds)
            over (partition by organization_id, current_step order by organization_id, current_step, created_at)
        = created_at_without_milliseconds
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['oe.organization_id','oe.current_step','onboarding_step_completed_by_profile_id']) }}
            as onboarding_step_id,
        oe.organization_id,
        dor.created_at as created_date,
        ios.cs_customer_tier,
        oe.current_step,
        oe.created_at_without_milliseconds as current_step_completed_datetime,
        oe.onboarding_step_completed_by_profile_id,
        case
            when
                oe.current_step in ('{{ signup_steps | join("', '") }}')
                then 'signup_step'
            when
                oe.current_step in ('{{ onboarding_steps | join("', '") }}')
                then 'onboarding_step'
        end as signup_or_onboarding_step
    from org_events as oe
        left join {{ ref('base_organization') }} as dor
            on oe.organization_id = dor.organization_id
        left join {{ ref('int_organization_salesforce') }} as ios
            on oe.organization_id = ios.organization_id
)

select * from final
