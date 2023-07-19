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

amplitude_sessions_contractors as (
    select distinct contractor_profile_id
    from {{ ref('int_amplitude_sessions') }}
),

amplitude_sessions_clients as (
    select distinct client_profile_id
    from {{ ref('int_amplitude_sessions') }}
),

final as (
    select
        object_construct(upper(dim_profile.profile_type), dim_profile.profile_id::varchar) as groups,
        object_construct('team_status', dim_profile.team_status,
                         'org_status', dim_profile.org_status) as group_properties
    from
        dim_profile
        left join amplitude_sessions_contractors
            on dim_profile.profile_id = amplitude_sessions_contractors.contractor_profile_id
            and dim_profile.profile_type = 'contractor'
        left join amplitude_sessions_clients
            on dim_profile.profile_id = amplitude_sessions_clients.client_profile_id
            and dim_profile.profile_type = 'client'
    where amplitude_sessions_contractors.contractor_profile_id is not null
        or amplitude_sessions_clients.client_profile_id is not null
)

select * from final
