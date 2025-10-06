-- stg_test_contracts.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'test_prod_data']
) }}

with main as (
    select distinct
        gs.id as test_contract_oid,
        cn.id as test_contract_id,
        'Contract OID provided by QA' as source,
        gs.inserted_at::timestamp_tz as updated_at
    from
        {{ source('google_sheets_inhouse_ingestion', 'test_ids_on_production') }} as gs
        inner join {{ source('deel_public', 'contract') }} as cn
            on cn.oid = test_contract_oid
    where
        gs.table_name = 'contract'

    union all

    select distinct
        c_cl.oid as test_contract_oid,
        c_cl.id as test_contract_id,
        'Contract tied to test client profile' as source,
        c_cl._fivetran_synced as updated_at
    from
        {{ ref('stg_test_profiles') }} as pr
        inner join {{ source('deel_public', 'contract') }} as c_cl
            on pr.test_profile_id = c_cl.client_id

    union all

    select distinct
        c_cr.oid as test_contract_oid,
        c_cr.id as test_contract_id,
        'Contracts tied to test creator profile' as source,
        c_cr._fivetran_synced as updated_at
    from
        {{ ref('stg_test_profiles') }} as pr2
        inner join {{ source('deel_public', 'contract') }} as c_cr
            on pr2.test_profile_id = c_cr.creator_id

    union all

    select distinct
        c_con.oid as test_contract_oid,
        c_con.id as test_contract_id,
        'Contracts tied to test contractor profile' as source,
        c_con._fivetran_synced as updated_at
    from
        {{ ref('stg_test_profiles') }} as gs
        inner join {{ source('deel_public', 'contract') }} as c_con
            on gs.test_profile_id = c_con.contractor_id

    union all

    select distinct
        c_t.oid as test_contract_oid,
        c_t.id as test_contract_id,
        'Contracts tied to test teams' as source,
        c_t._fivetran_synced as updated_at
    from
        {{ ref('stg_test_teams') }} as tt
        inner join {{ source('deel_public', 'contract') }} as c_t
            on tt.test_team_id = c_t.team_id

    union all

    select distinct
        c_le.oid as test_contract_oid,
        c_le.id as test_contract_id,
        'Contracts tied to test legal entity' as source,
        c_le._fivetran_synced as updated_at
    from
        {{ ref('stg_test_legal_entities') }} as le
        inner join {{ source('deel_public', 'contract') }} as c_le
            on le.test_legal_entity_id = c_le.client_legal_entity_id
)

select
    test_contract_oid,
    test_contract_id,
    source,
    test_contract_id || '-' || source as composite_key,
    updated_at
from main
