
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
        t.id as time_off_approval_id,
        t.status as approval_status
    from {{ source('deel_time_off_stream', 'time_off_approvals_live') }} as t
    left join {{ source('deel_time_off_stream', 'profiles_live') }} as p
        on t.reviewer_profile_id = p.id
    left join {{ source('deel_public_stream', 'hris_profiles') }} as h
        on p.hris_profile_id = h.oid
    left join {{ source('deel_public_stream', 'organizations_live') }} as orgs
        on h.organization_id = orgs.id
    inner join ddd_orgs
        on orgs.public_id = ddd_orgs.organization_id
    where t."_meta/op" != 'd'
    and p."_meta/op" != 'd'
    and h."_meta/op" != 'd'
),

ddd as (

    select s.*
    from {{ ref('fact_time_off_approvals_source') }} as s
    inner join ddd_orgs
        on s.organization_id = ddd_orgs.organization_id

)

{{ get_mismatching_data(
        column_list = ['approval_status'],
        table_1 = 'raw',
        table_2 = 'ddd',
        alias_1 = 'raw',
        alias_2 = 'ddd',
        join_key = 'time_off_approval_id') }}
