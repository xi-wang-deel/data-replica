-- new_amplitude_group_properties.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily']
) }}

with profiles as (
    select *
    from {{ ref('dim_profile') }}
),

contracts as (
    select *
    from {{ ref('fact_contracts') }}
    where is_active_now
),

active_contractor_contracts as (
    select
        contractor_profile_id as profile_id,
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
        employee_profile_id as profile_id,
        count(distinct contract_id) as num_active_employee_contracts
    from contracts
    where
        contract_type = 'eor'
    group by 1
),

active_direct_employee_contracts as (
    select
        contractor_profile_id as profile_id,
        count(distinct contract_id) as num_active_direct_employee_contracts
    from analytics.dbt_postgres_rds.fact_contracts
    where
        contract_type = 'global_payroll'
    group by 1
),

active_hris_direct_employee_contracts as (
    select
        contractor_profile_id as profile_id,
        count(distinct contract_id) as num_active_hris_direct_employee_contracts
    from analytics.dbt_postgres_rds.fact_contracts
    where
        contract_type = 'hris_direct_employee'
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
            'pay_as_you_go_time_based', 'eor', 'hris_direct_employer', 'global_payroll'
        )
    group by 1
),

amplitude_events_contractors as (
    select distinct contractor_profile_id
    from {{ ref('int_amplitude_events') }}
),

amplitude_events_clients as (
    select distinct client_profile_id
    from {{ ref('int_amplitude_events') }}
),

amplitude_events_direct_employees as (
    select distinct direct_employee_profile_id
    from {{ ref('int_amplitude_events') }}
),

amplitude_events_hris_direct_employees as (
    select distinct hris_employee_profile_id
    from {{ ref('int_amplitude_events') }}
),

amplitude_events_employees as (
    select distinct employee_profile_id
    from {{ ref('int_amplitude_events') }}
),

final as (
    select
        profiles.profile_type as profile_type,
        profiles.profile_uuid as profile_id,
        profiles.is_employee as is_employee, --used later on the Amplitude SQL layer to identify employees marked as contractors
        object_construct(
            'team_status', profiles.team_status,
            'org_status', profiles.org_status,
            'country', profiles.country,
            'deel_hr_enabled', profiles.deel_hr_enabled,
            'num_active_contractor_contracts', active_contractor_contracts.num_active_contractor_contracts,
            'num_active_employee_contracts', active_employee_contracts.num_active_employee_contracts,
            'num_active_direct_employee_contracts', active_direct_employee_contracts.num_active_direct_employee_contracts,
            'num_active_hris_direct_employee_contracts', active_hris_direct_employee_contracts.num_active_hris_direct_employee_contracts,
            'num_active_client_contracts', active_client_contracts.num_active_client_contracts,
            'created_at', profiles.created_at,
            'organization_id', profiles.last_organization_id,
            'deel_profile_id', profiles.profile_id
        ) as group_properties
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
        left join active_client_contracts
            on
                profiles.profile_id = active_client_contracts.profile_id
                and profiles.profile_type = 'client'
        left join amplitude_events_contractors
            on
                profiles.profile_uuid = amplitude_events_contractors.contractor_profile_id
                and profiles.profile_type = 'contractor'
        left join amplitude_events_clients
            on
                profiles.profile_uuid = amplitude_events_clients.client_profile_id
                and profiles.profile_type = 'client'
        left join amplitude_events_direct_employees
            on
                profiles.profile_uuid = amplitude_events_direct_employees.direct_employee_profile_id
                and profiles.profile_type = 'direct_employee'
        left join amplitude_events_hris_direct_employees
            on
                profiles.profile_uuid = amplitude_events_hris_direct_employees.hris_employee_profile_id
                and profiles.profile_type = 'hris_direct_employee'
        left join amplitude_events_employees
            on
                profiles.profile_uuid = amplitude_events_employees.employee_profile_id
                and profiles.profile_type = 'contractor'
                and profiles.is_employee = true
    where
        amplitude_events_contractors.contractor_profile_id is not null
        or amplitude_events_clients.client_profile_id is not null
        or amplitude_events_direct_employees.direct_employee_profile_id is not null
        or amplitude_events_hris_direct_employees.hris_employee_profile_id is not null
        or amplitude_events_employees.employee_profile_id is not null
)

select * from final
