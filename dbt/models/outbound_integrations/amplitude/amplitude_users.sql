-- amplitude_users.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily']
) }}

with dim_profile as (
    select * from {{ ref('dim_profile') }}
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

amplitude_events_employees as (
    select distinct employee_profile_id
    from {{ ref('int_amplitude_events') }}
),

active_contracts as (
    select
        contractor_profile_id as profile_id,
        count(distinct contract_id) as num_active_contracts
    from {{ ref('fact_contracts') }}
    where is_active_now
    group by 1
),

final as (
    select
        object_construct(upper(dim_profile.profile_type), dim_profile.profile_id::varchar) as groups,
        object_construct('team_status', dim_profile.team_status,
                         'org_status', dim_profile.org_status,
                         'country', dim_profile.country,
                         'deel_hr_enabled', dim_profile.deel_hr_enabled,
                         'num_active_contracts', active_contracts.num_active_contracts,
                         'created_at', dim_profile.created_at) as group_properties
    from
        dim_profile
        left join active_contracts
            on dim_profile.profile_id = active_contracts.profile_id
        left join amplitude_events_contractors
            on dim_profile.profile_id = amplitude_events_contractors.contractor_profile_id
            and dim_profile.profile_type = 'contractor'
        left join amplitude_events_clients
            on dim_profile.profile_id = amplitude_events_clients.client_profile_id
            and dim_profile.profile_type = 'client'
        left join amplitude_events_direct_employees
            on dim_profile.profile_id = amplitude_events_direct_employees.direct_employee_profile_id
            and dim_profile.profile_type = 'direct_employee'
        left join amplitude_events_employees
            on dim_profile.profile_id = amplitude_events_employees.employee_profile_id
            and dim_profile.profile_type = 'employee'
    where amplitude_events_contractors.contractor_profile_id is not null
        or amplitude_events_clients.client_profile_id is not null
        or amplitude_events_direct_employees.direct_employee_profile_id is not null
        or amplitude_events_employees.employee_profile_id is not null
)

select * from final
