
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
        le.id as legal_entity_id,
        le.name as legal_entity_name
    from {{ source('deel_public', 'legalentities') }} as le
    left join {{ ref('bad_entities_data') }} as be
        on le.id = be.entity_id
    left join {{ source('deel_public', 'organizations') }} as orgs
        on le.organizationid::varchar = orgs.id::varchar
    inner join ddd_orgs
        on orgs.public_id::varchar = ddd_orgs.organization_id::varchar
    where
        le._fivetran_deleted = false
        and le.deletedat is null
        and be.entity_id is null
        and {{ filter_out_test_entity_id('le.id') }}

),

ddd as (

    select s.*
    from {{ ref('dim_customer_legal_entities_source') }} as s
    inner join ddd_orgs
        on s.organization_id = ddd_orgs.organization_id
)

{{ get_mismatching_data(
        column_list = ['legal_entity_name'],
        table_1 = 'raw',
        table_2 = 'ddd',
        alias_1 = 'raw',
        alias_2 = 'ddd',
        join_key = 'legal_entity_id') }}
