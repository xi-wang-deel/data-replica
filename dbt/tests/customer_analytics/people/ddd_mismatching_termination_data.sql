
-- Slack Channel Name: #data-ddd-warnings
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C080P40A1T5'},
    enabled = False
) }}

with ddd_orgs as (

    select distinct organization_id
    from {{ ref('organization_access_entitlements') }}
    where snowflake_account is not null

),

raw as (

    select
        contract_id,
        'ic' as contract_type_main
    from {{ source('deel_public_stream', 'contract_terminations') }}
    where
        coalesce(version_status, 'ACTUAL') = 'ACTUAL'
        and "_meta/op" != 'd'

    union all

    select
        ec.contractid as contract_id,
        'eor' as contract_type_main
    from {{ source('deel_eor_experience_stream', 'termination_flows') }} as t
        left join {{ source('deel_public_stream', 'eorcontracts') }} as ec
            on t.eor_contract_id = ec.id
    where t.status != 'CANCELLED'
    and t."_meta/op" != 'd'
    and ec."_meta/op" != 'd'

    union all

    select
        peo.deel_contract_id as contract_id,
        'peo' as contract_type_main
    from {{ source('deel_peo_stream', 'peo_employee_terminations') }} as t
    left join {{ source('deel_peo_stream', 'peo_contracts') }} as peo
        on t.peo_contract_id = peo.id
    where t."_meta/op" != 'd'
    and peo."_meta/op" != 'd'

    union all

    select
        contract_id,
        'hris' as contract_type_main
    from {{ source('deel_public_stream', 'hris_termination_details') }}
    where "_meta/op" != 'd'
    and status != 'CANCELED'
    qualify row_number() over (
        partition by contract_id order by
            case
                when status = 'EXECUTED' then 0
                when status = 'PENDING' then 1
                when status = 'REQUESTED' then 2
                else 3
            end
    ) = 1

),

raw_filtered as (

    select raw.*
    from raw
    left join {{ source('deel_public_stream', 'contract') }} as c
        on raw.contract_id = c.id
    left join {{ source('deel_public_stream', 'teams') }} as t
        on c.team_id = t.id
    left join {{ source('deel_public_stream', 'organizations_live') }} as orgs
        on t.organizationid = orgs.id
    inner join ddd_orgs
        on orgs.public_id = ddd_orgs.organization_id
    where c."_meta/op" != 'd'
    and c.deleted_at is null
    and t."_meta/op" != 'd'

),

ddd as (

    select s.*
    from {{ ref('dim_worker_terminations_source') }} as s
    inner join ddd_orgs
        on s.organization_id = ddd_orgs.organization_id

)

{{ get_mismatching_data(
        table_1 = 'raw_filtered',
        table_2 = 'ddd',
        alias_1 = 'raw',
        alias_2 = 'ddd',
        join_key = 'contract_id') }}
