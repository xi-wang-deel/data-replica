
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
        t.status
    from {{ source('deel_time_off_stream', 'time_offs_live') }} as t
    left join {{ source('deel_time_off_stream', 'profiles_live') }} as requestor_p
        on t.requester_profile_id = requestor_p.id
    left join {{ source('deel_time_off_stream', 'profiles_live') }} as recipient_p
        on t.recipient_profile_id = recipient_p.id
    left join {{ source('deel_public_stream', 'hris_profiles') }} as requestor_h
        on requestor_p.hris_profile_id = requestor_h.oid
    left join {{ source('deel_public_stream', 'hris_profiles') }} as recipient_h
        on recipient_p.hris_profile_id = recipient_h.oid
    left join {{ source('deel_public_stream', 'organizations_live') }} as orgs
        on coalesce(requestor_h.organization_id, recipient_h.organization_id) = orgs.id
    inner join ddd_orgs
        on orgs.public_id = ddd_orgs.organization_id
    left join raw.deel_public.contract as c
        on coalesce(requestor_h.id, recipient_h.id)  = c.hris_profile_id
            and c.contract_type = 'eor'
    where t."_meta/op" != 'd'
    and coalesce(requestor_p._fivetran_deleted, false) = false
    and coalesce(recipient_p._fivetran_deleted, false) = false
    and coalesce(requestor_h._fivetran_deleted, false) = false
    and coalesce(recipient_h._fivetran_deleted, false) = false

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
