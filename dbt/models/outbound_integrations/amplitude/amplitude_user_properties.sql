-- amplitude_user_properties.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily']
) }}

with users as (
    select *
    from {{ ref('dim_user') }}
),

amplitude_events_contractors as (
    select distinct
        trim(user_id, '@') as user_id,
        contractor_profile_id
    from {{ ref('int_amplitude_events') }}
),

amplitude_events_clients as (
    select distinct
        trim(user_id, '@') as user_id,
        client_profile_id
    from {{ ref('int_amplitude_events') }}
),

amplitude_events_direct_employees as (
    select distinct
        trim(user_id, '@') as user_id,
        direct_employee_profile_id
    from {{ ref('int_amplitude_events') }}
),

amplitude_events_employees as (
    select distinct
        trim(user_id, '@') as user_id,
        employee_profile_id
    from {{ ref('int_amplitude_events') }}
),

final as (
    select distinct
        users.user_id::varchar as user_id,
        object_construct('hashed_email', sha2_binary(users.normalized_email, 256)) as user_properties
    from
        users
        left join amplitude_events_contractors
            on
                users.user_id = amplitude_events_contractors.user_id
                and amplitude_events_contractors.contractor_profile_id is not null
        left join amplitude_events_clients
            on
                users.user_id = amplitude_events_clients.user_id
                and amplitude_events_clients.client_profile_id is not null
        left join amplitude_events_direct_employees
            on
                users.user_id = amplitude_events_direct_employees.user_id
                and amplitude_events_direct_employees.direct_employee_profile_id is not null
        left join amplitude_events_employees
            on
                users.user_id = amplitude_events_employees.user_id
                and amplitude_events_employees.employee_profile_id is not null
)

select * from final
