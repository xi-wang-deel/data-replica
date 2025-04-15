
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
        payslips.id as payslip_id,
        contracts.oid as contract_id
    from {{ source('deel_public', 'payslips') }} as payslips
    left join {{ source('deel_public', 'eorcontracts') }} as eorc
        on payslips.eorcontractid = eorc.id
    left join {{ source('deel_public', 'contract') }} as contracts
            on
                coalesce(eorc.contractid, payslips.global_payroll_contract_id, payslips.peo_contract_id, payslips.hris_contract_id)
                = contracts.id
            and contracts._fivetran_deleted = false
            and contracts.deleted_at is null
    left join {{ source('deel_public', 'teams') }} as t
        on contracts.team_id = t.id
        and t._fivetran_deleted = false
    left join {{ source('deel_public', 'organizations') }} as orgs
        on t.organizationid = orgs.id
    inner join ddd_orgs
        on orgs.public_id = ddd_orgs.organization_id
    where payslips.deletedat is null
    and payslips._fivetran_deleted = false
    and not (contracts.contract_type = 'eor' and orgs.id != 3536)

),

ddd as (

    select s.*
    from {{ ref('fact_worker_payslips_source') }} as s
    inner join ddd_orgs
        on s.organization_id = ddd_orgs.organization_id

)

{{ get_mismatching_data(
        column_list = ['contract_id'],
        table_1 = 'raw',
        table_2 = 'ddd',
        alias_1 = 'raw',
        alias_2 = 'ddd',
        join_key = 'payslip_id') }}
