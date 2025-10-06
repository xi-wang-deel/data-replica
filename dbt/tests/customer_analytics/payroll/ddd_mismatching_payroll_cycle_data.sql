
-- Slack Channel Name: #data-ddd-warnings
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C080P40A1T5'}
) }}

with ddd_orgs as (

    select distinct organization_id
    from {{ ref('organization_access_entitlements') }}
    where snowflake_account is not null

),

raw as (

    select
        events.id as payroll_event_id,
        events."START" as cycle_start_date,
        events."END" as cycle_end_date
    from {{ source('deel_employments_stream', 'payroll_events') }} as events
    left join {{ source('deel_employments_stream', 'payroll_settings') }} as settings
       on events.payroll_settings_id = settings.id
    left join {{ source('deel_public_stream', 'legalentities') }} as entities
        on settings.payroll_legal_entity_id = entities.id
    left join {{ ref('bad_entities_data') }} as be
        on entities.id = be.entity_id
    left join {{ source('deel_public_stream', 'organizations_live') }} as orgs
        on entities.organizationid = orgs.id
    inner join ddd_orgs
        on orgs.public_id = ddd_orgs.organization_id
    where
        events."_meta/op" != 'd'
        and entities.deletedat is null
        and be.entity_id is null
        and (settings.experience_type != 'EOR'  or entities.organizationid = 3536)
),

ddd as (

    select s.*
    from {{ ref('fact_entity_payroll_cycles_source') }} as s
    inner join ddd_orgs
        on s.organization_id = ddd_orgs.organization_id

)

{{ get_mismatching_data(
        column_list = ['cycle_start_date', 'cycle_end_date'],
        table_1 = 'raw',
        table_2 = 'ddd',
        alias_1 = 'raw',
        alias_2 = 'ddd',
        join_key = 'payroll_event_id') }}
