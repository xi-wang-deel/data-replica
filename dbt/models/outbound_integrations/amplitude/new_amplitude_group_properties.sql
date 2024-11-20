-- new_amplitude_group_properties.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key='profile_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily']
) }}
 -- noqa: disable=LT02
with profiles as (
    select *
    from {{ ref('dim_profile') }}
),

organizations as (
    select *
    from {{ ref('dim_organization') }}
    where first_payment_date is not null
),

contracts as (
    select *
    from {{ ref('int_contracts') }}
    where
        is_active_now
        {% if is_incremental() %}
            and created_at >= (select dateadd(day, -1, max(updated_at)) from {{ this }})
        {% endif %}
),

active_contractor_contracts as (
    select
        worker_profile_id as profile_id,
        count(distinct contract_id) as num_active_contractor_contracts
    from contracts
    where
        contract_type in (
            'ongoing_time_based', 'payg_milestones', 'payg_tasks',
            'pay_as_you_go_time_based'
        )
    group by 1
),

active_employee_contracts as (
    select
        worker_profile_id as profile_id,
        count(distinct contract_id) as num_active_employee_contracts
    from contracts
    where
        contract_type = 'eor'
    group by 1
),

active_direct_employee_contracts as (
    select
        worker_profile_id as profile_id,
        count(distinct contract_id) as num_active_direct_employee_contracts
    from contracts
    where
        contract_type = 'global_payroll'
    group by 1
),

active_hris_direct_employee_contracts as (
    select
        worker_profile_id as profile_id,
        count(distinct contract_id) as num_active_hris_direct_employee_contracts
    from contracts
    where
        contract_type = 'hris_direct_employee'
    group by 1
),

active_peo_employee_contracts as (
    select
        worker_profile_id as profile_id,
        count(distinct contract_id) as num_active_peo_employee_contracts
    from contracts
    where
        contract_type = 'peo'
    group by 1
),

active_client_contracts as (
    select
        client_profile_id as profile_id,
        count(distinct contract_id) as num_active_client_contracts
    from contracts
    where
        contract_type in (
            'ongoing_time_based', 'payg_milestones', 'payg_tasks',
            'pay_as_you_go_time_based', 'eor', 'hris_direct_employer', 'global_payroll',
            'peo'
        )
    group by 1
),


{% set profile_columns = [
    "contractor_profile_uuid",
    "client_profile_uuid",
    "direct_employee_profile_uuid",
    "hris_employee_profile_uuid",
    "employee_profile_uuid",
    "peo_employee_profile_uuid"
] %}

{% for column in profile_columns %}

    amplitude_events_{{ column }} as (
        select distinct {{ column }}
        from {{ ref('int_amplitude_events') }}
        where
            user_id is not null
            {% if is_incremental() %}
                and event_at >= (select dateadd(day, -1, max(updated_at)) from {{ this }})
            {% endif %}
    ),
{% endfor %}

final as (
    select
        profiles.profile_type as profile_type,
        profiles.profile_uuid as profile_id,
        profiles.is_employee as is_employee, --used later on the Amplitude SQL layer to identify employees marked as contractors
        object_construct(
            'team_status', profiles.team_status,
            'org_status', profiles.org_status,
            'country', profiles.country,
            'deel_hr_enabled', profiles.is_deel_hr_enabled,
            'org_role_latest', profiles.org_role_latest,
            'team_role_latest', profiles.team_role_latest,
            'job_title', profiles.job_title,
            'onboarding_status', profiles.onboarding_status,
            'num_active_contractor_contracts', active_contractor_contracts.num_active_contractor_contracts,
            'num_active_employee_contracts', active_employee_contracts.num_active_employee_contracts,
            'num_active_direct_employee_contracts', active_direct_employee_contracts.num_active_direct_employee_contracts,
            'num_active_hris_direct_employee_contracts', active_hris_direct_employee_contracts.num_active_hris_direct_employee_contracts,
            'num_active_peo_employee_contracts', active_peo_employee_contracts.num_active_peo_employee_contracts,
            'num_active_client_contracts', active_client_contracts.num_active_client_contracts,
            'created_at', profiles.created_at,
            'organization_id', profiles.last_organization_id,
            'deel_profile_id', profiles.profile_id,
            'is_organization_churned', organizations.is_churn,
            'global_payroll_enabled', profiles.is_global_payroll_enabled,
            'is_deel_card_user', profiles.is_deel_card_user,
            'cs_customer_tier', organizations.cs_customer_tier,
            'is_deel_employee', profiles.is_deel_employee,
            'is_onboarding_completed', organizations.is_onboarding_completed,
            'is_deel_hr_onboarding_completed', organizations.is_deel_hr_onboarding_completed
        ) as group_properties,
        current_timestamp as updated_at
    from
        profiles
        left join active_contractor_contracts
            on
                profiles.profile_id = active_contractor_contracts.profile_id
                and profiles.profile_type = 'contractor'
        left join active_employee_contracts
            on
                profiles.profile_id = active_employee_contracts.profile_id
                and profiles.profile_type = 'contractor'
                and profiles.is_employee = true
        left join active_direct_employee_contracts
            on
                profiles.profile_id = active_direct_employee_contracts.profile_id
                and profiles.profile_type = 'direct_employee'
        left join active_hris_direct_employee_contracts
            on
                profiles.profile_id = active_hris_direct_employee_contracts.profile_id
                and profiles.profile_type = 'hris_direct_employee'
        left join active_peo_employee_contracts
            on
                profiles.profile_id = active_peo_employee_contracts.profile_id
                and profiles.profile_type = 'peo_employee'
        left join active_client_contracts
            on
                profiles.profile_id = active_client_contracts.profile_id
                and profiles.profile_type = 'client'
        left join amplitude_events_contractor_profile_uuid
            on
                profiles.profile_uuid = amplitude_events_contractor_profile_uuid.contractor_profile_uuid
                and profiles.profile_type = 'contractor'
        left join amplitude_events_client_profile_uuid
            on
                profiles.profile_uuid = amplitude_events_client_profile_uuid.client_profile_uuid
                and profiles.profile_type = 'client'
        left join amplitude_events_direct_employee_profile_uuid
            on
                profiles.profile_uuid = amplitude_events_direct_employee_profile_uuid.direct_employee_profile_uuid
                and profiles.profile_type = 'direct_employee'
        left join amplitude_events_hris_employee_profile_uuid
            on
                profiles.profile_uuid = amplitude_events_hris_employee_profile_uuid.hris_employee_profile_uuid
                and profiles.profile_type = 'hris_direct_employee'
        left join amplitude_events_employee_profile_uuid
            on
                profiles.profile_uuid = amplitude_events_employee_profile_uuid.employee_profile_uuid
                and profiles.profile_type = 'contractor'
                and profiles.is_employee = true
        left join amplitude_events_peo_employee_profile_uuid
            on
                profiles.profile_uuid = amplitude_events_peo_employee_profile_uuid.peo_employee_profile_uuid
                and profiles.profile_type = 'peo_employee'
        left join organizations
            on
                profiles.last_organization_id = organizations.organization_id
                and profiles.profile_type = 'client'
    where
        amplitude_events_contractor_profile_uuid.contractor_profile_uuid is not null
        or amplitude_events_client_profile_uuid.client_profile_uuid is not null
        or amplitude_events_direct_employee_profile_uuid.direct_employee_profile_uuid is not null
        or amplitude_events_hris_employee_profile_uuid.hris_employee_profile_uuid is not null
        or amplitude_events_employee_profile_uuid.employee_profile_uuid is not null
        or amplitude_events_peo_employee_profile_uuid.peo_employee_profile_uuid is not null
)

select * from final
