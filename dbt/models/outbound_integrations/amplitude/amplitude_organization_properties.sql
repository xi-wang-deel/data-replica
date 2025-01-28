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
    select
        organization_uuid,
        organization_id,
        is_churn,
        cs_customer_tier,
        is_onboarding_completed,
        is_deel_hr_enabled,
        is_deel_hr_onboarding_completed,
        is_global_payroll_enabled,
        org_age_in_months,
        count_total_contracts_active,
        count_eor_contracts_active,
        count_milestone_contracts_active + count_fixed_contracts_active + count_payg_contracts_active
            as count_ic_contracts_active,
        count_shielded_contracts_active,
        count_gp_contracts_active,
        count_hris_contracts_active,
        count_peo_contracts_active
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
            'is_deel_hr_enabled', organizations.is_deel_hr_enabled,
            'is_deel_hr_onboarding_completed', organizations.is_deel_hr_onboarding_completed,
            'is_global_payroll_enabled', organizations.is_global_payroll_enabled,
            'deel_organization_id', organizations.organization_id,
            'org_age_in_months', organizations.org_age_in_months,
            'count_total_contracts_active', organizations.count_total_contracts_active,
            'count_eor_contracts_active', organizations.count_eor_contracts_active,
            'count_ic_contracts_active', organizations.count_ic_contracts_active,
            'count_shielded_contracts_active', organizations.count_shielded_contracts_active,
            'count_gp_contracts_active', organizations.count_gp_contracts_active,
            'count_hris_contracts_active', organizations.count_hris_contracts_active,
            'count_peo_contracts_active', organizations.count_peo_contracts_active
        ) as group_properties,
        current_timestamp as updated_at
    from
        organizations
        inner join amplitude_events_organizations
            on organizations.organization_uuid = amplitude_events_organizations.organization_uuid
)

select * from final
