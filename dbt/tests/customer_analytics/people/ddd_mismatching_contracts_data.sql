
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
        c.oid as contract_id,
        c.status,
        c.name as contract_name
    from {{ source('deel_public_stream', 'contract') }} as c
    left join {{ source('deel_public_stream', 'teams') }} as t
        on c.team_id = t.id
    left join {{ source('deel_public_stream', 'organizations_live') }} as orgs
        on t.organizationid = orgs.id
    inner join ddd_orgs
        on orgs.public_id = ddd_orgs.organization_id
    where
        {{ generate_contract_type_main('c.contract_type') }} is not null
        and c."_meta/op" != 'd'
        and c.deleted_at is null
        and t."_meta/op" != 'd'

),

ddd as (

    select s.*
    from {{ ref('dim_worker_contracts_source') }} as s
    inner join ddd_orgs
        on s.organization_id = ddd_orgs.organization_id

)

{{ get_mismatching_data(
        column_list = ['status', 'contract_name'],
        table_1 = 'raw',
        table_2 = 'ddd',
        alias_1 = 'raw',
        alias_2 = 'ddd',
        join_key = 'contract_id') }}
