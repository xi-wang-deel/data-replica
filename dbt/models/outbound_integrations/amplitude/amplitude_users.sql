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

amplitude_sessions as (
    select distinct try_to_numeric(user_id) as user_id
    from {{ ref('int_amplitude_sessions') }}
),

final as (
    select
        object_construct(upper(dim_profile.profile_type), dim_profile.user_id::varchar) as groups,
        object_construct('team_status', dim_profile.team_status,
                     'org_status', dim_profile.org_status) as group_properties
    from
        dim_profile
        inner join amplitude_sessions
            on dim_profile.user_id = amplitude_sessions.user_id
)

select * from final
