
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
        t.id as time_off_id,
        iff(c.contract_type = 'eor', null, t.status) as status
    from {{ source('deel_time_off', 'time_offs') }} as t
    left join {{ source('deel_time_off', 'profiles') }} as p
        on t.requester_profile_id = p.id
    left join {{ source('deel_public', 'hris_profiles') }} as h
        on p.hris_profile_id = h.oid
    left join {{ source('deel_public', 'organizations') }} as orgs
        on h.organization_id = orgs.id
    inner join ddd_orgs
        on orgs.public_id = ddd_orgs.organization_id
    left join {{ source('deel_public', 'contract') }} as c
        on h.id = c.hris_profile_id
            and c.contract_type = 'eor'
    where t._fivetran_deleted = false
    and p._fivetran_deleted = false
    and h._fivetran_deleted = false

),

ddd as (

    select s.*
    from {{ ref('dim_time_off_requests_source') }} as s
    inner join ddd_orgs
        on s.organization_id = ddd_orgs.organization_id

)

{{ get_mismatching_data(
        column_list = [],
        table_1 = 'raw',
        table_2 = 'ddd',
        alias_1 = 'raw',
        alias_2 = 'ddd',
        join_key = 'time_off_id') }}
