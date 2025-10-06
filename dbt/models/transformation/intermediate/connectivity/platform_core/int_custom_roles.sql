-- int_custom_roles.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['bi_daily']
) }}

with roles as (

    select
        role_id,
        organization_id,
        role_name,
        role_description,
        role_scope,
        role_type,
        case
            when array_size(permission_sets) = 0 then null
            else array_to_string(array_sort(permission_sets::array), ', ')
        end as permissions,
        role_created_at
    from {{ ref('stg_deel_public__roles') }}
    where role_id > 0

),

custom_roles_assignments as (

    select
        profile_id,
        team_id,
        role_id
    from {{ ref('stg_deel_public__team_profiles') }}
    where
        role_id > 0
        and role = 'CUSTOM'

),

events as (

    select
        organization_audit_event_id as event_id,
        organization_id,
        entity_id,
        -- Extract profile_id and team_id from entity_id
        nullif(split_part(entity_id, '|', 1), '') as profile_id,
        nullif(split_part(entity_id, '|', 2), '') as team_id,
        table_name,
        iff(event_name = 'Custom Role Created', 'custom_role_created', 'custom_role_assigned') as event_type,
        changed_at as event_created_at,
        payload
    from {{ ref('stg_deel_public__organization_audit_events') }}
    where
        entity_id is not null
        and event_name in ('Custom Role Created', 'Assigned Role')
        and action = 'INSERT'

),

custom_roles_created as (

    select
        events.event_id,
        events.organization_id,
        null as profile_id,
        null as team_id,
        roles.role_id,
        events.event_type,
        roles.role_name,
        roles.role_scope,
        roles.role_type,
        roles.role_description,
        roles.permissions,
        roles.role_created_at as event_created_at,
        events.payload
    from events
        inner join roles
            on events.entity_id = roles.role_id
    where events.event_type = 'custom_role_created'

),

custom_roles_assigned as (

    select
        events.event_id,
        events.organization_id,
        custom_roles_assignments.profile_id,
        custom_roles_assignments.team_id,
        custom_roles_assignments.role_id,
        events.event_type,
        roles.role_name,
        roles.role_scope,
        roles.role_type,
        roles.role_description,
        roles.permissions,
        events.event_created_at,
        events.payload
    from events
        inner join custom_roles_assignments
            on
                events.profile_id = custom_roles_assignments.profile_id
                and events.team_id = custom_roles_assignments.team_id
        inner join roles
            on custom_roles_assignments.role_id = roles.role_id
    where events.event_type = 'custom_role_assigned'
    qualify -- Keep the most recent assigned role for each organizaton, profile and team
        row_number()
            over (
                partition by
                    events.organization_id, custom_roles_assignments.profile_id, custom_roles_assignments.team_id, custom_roles_assignments.role_id
                order by events.event_created_at desc
            )
        = 1

),

final as (

    select *
    from custom_roles_created
    union all
    select *
    from custom_roles_assigned

)

select *
from final
