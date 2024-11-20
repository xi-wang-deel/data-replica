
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
        h.id as hris_profile_id,
        coalesce(h.preferred_first_name, first_name) as preferred_first_name,
        coalesce(h.preferred_last_name, last_name) as preferred_last_name
    from {{ source('deel_public', 'hris_profiles') }} as h
    left join {{ source('deel_public', 'organizations') }} as orgs
        on h.organization_id = orgs.id
    inner join ddd_orgs
        on orgs.public_id = ddd_orgs.organization_id
    where h._fivetran_deleted = false

),

ddd as (

    select s.*
    from {{ ref('dim_workers_source') }} as s
    inner join ddd_orgs
        on s.organization_id = ddd_orgs.organization_id

)

{{ get_mismatching_data(
        column_list = ['preferred_first_name', 'preferred_last_name'],
        table_1 = 'raw',
        table_2 = 'ddd',
        alias_1 = 'raw',
        alias_2 = 'ddd',
        join_key = 'hris_profile_id') }}
