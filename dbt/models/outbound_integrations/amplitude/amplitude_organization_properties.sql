-- amplitude_organization_properties.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key='organization_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily']
) }}

with organizations as (
    select *
    from {{ ref('dim_organization') }}
    where first_payment_date is not null
),

    amplitude_events_organizations as (
        select distinct organization_uuid
        from {{ ref('int_amplitude_events') }}
            {% if is_incremental() %}
                where event_at >= (select dateadd(day, -30, max(updated_at)) from {{ this }})
            {% endif %}
),

final as (
    select
        organizations.organization_uuid as organization_id,
        object_construct(
            'is_organization_churned', organizations.is_churn,
            'cs_customer_tier', organizations.cs_customer_tier,
            'is_onboarding_completed', organizations.is_onboarding_completed,
            'is_deel_hr_onboarding_completed', organizations.is_deel_hr_onboarding_completed
        ) as group_properties,
        current_timestamp as updated_at
    from
        organizations
        join amplitude_events_organizations
            on organizations.organization_uuid = amplitude_events_organizations.organization_uuid
)

select * from final