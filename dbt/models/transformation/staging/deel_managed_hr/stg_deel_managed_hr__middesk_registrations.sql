-- stg_deel_managed_hr__middesk_registrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_managed_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as middesk_registration_id,
        middesk_registration_id as middesk_registration_oid,
        legal_entity_id,
        organization_id,
        deel_profile_id,
        jira_issue_id,

        -- Strings
        state as middesk_registration_state,
        status as middesk_registration_status,
        registration_url,
        city,
        jira_issue_key,

        --Booleans
        wants_foreign_reg,
        wants_sui,
        wants_swh,
        wants_local_reg,
        is_peo,

        /* rule discussed with eng team */
        status = 'manual' as has_jira_ticket_open,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(items::varchar) as items,
        parse_json(agencies::varchar) as agencies

    from {{ source('deel_managed_hr_stream', 'middesk_registrations') }}
    where "_meta/op" != 'd'
)

select *
from final
