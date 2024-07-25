-- int_custom_role_assignment_details.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        audit_events.organization_audit_event_id,
        audit_events.audit_id,
        audit_events.transaction_id,
        audit_events.assignee_profile_id,
        audit_events.event_name,
        audit_events.created_at,
        audit_events.organization_id,
        -- this boolean is used to identify if the role was assigned/created by a Deel employee
        audit_events.deel_email is not null as was_assigned_by_deel,
        profiles.profile_id as assigning_profile_id,
        case
            when audit_events.event_name = 'Assigned Role' then audit_events.payload:context:detailRows[1]:name::varchar
            when audit_events.event_name = 'Custom Role Created' then audit_events.payload:context:detailRows[1]:value::varchar
        end as scope,
        audit_events.payload:context:detailRows[0]:value::varchar as role_name,
        roles.role = 'CUSTOM' and audit_events.event_name = 'Assigned Role' as is_assigned_role_custom,
        roles.role_description
    from {{ ref('stg_deel_public__organization_audit_events') }} as audit_events
        inner join {{ ref('stg_deel_public__roles') }} as roles
            on
                audit_events.payload:context:detailRows[0]:value = roles.role_name
                and audit_events.organization_id = roles.organization_id
        left join {{ ref('stg_deel_public__profile') }} as profiles
            on
                audit_events.assigning_profile_email = profiles.email
                and profiles.profile_type = 'client'
    where audit_events.event_name in ('Assigned Role', 'Custom Role Created')
)

select * from final
