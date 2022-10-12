{{ config(
    materialized = "incremental",
    schema = "cleaning_inputs",
    tags = ["hourly", "test_prod_data"],
    unique_key = 'composite_key',
    on_schema_change = "sync_all_columns"
) }}

select
    test_contract_oid,
    test_contract_id,
    source,
    test_contract_id || '-' || source as composite_key,
    updated_at
from(
    select
        distinct
        gs.id as test_contract_oid,
        cn.id as test_contract_id,
        'Contract OID provided by QA' as source,
        gs._fivetran_synced as updated_at
    from
        {{ source('google_sheets', 'test_ids_on_production') }} gs
        join {{ source('deel_public', 'contract') }} cn
            on cn.oid = test_contract_oid
    where
        gs.table_name = 'contract'
    {% if is_incremental() %}
        and gs._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}

    union all

    select
        distinct
        c_cl.oid as test_contract_oid,
        c_cl.id as test_contract_id,
        'Contract tied to test client profile' as source,
        c_cl._fivetran_synced as updated_at
    from
        {{ ref('stg_test_profiles') }} pr
        join {{ source('deel_public', 'contract') }} c_cl
            on c_cl.client_id = pr.test_profile_id
    {% if is_incremental() %}
        where c_cl._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}

    union all

    select
        distinct
        c_cr.oid as test_contract_oid,
        c_cr.id as test_contract_id,
        'Contracts tied to test creator profile' as source,
        c_cr._fivetran_synced as updated_at
    from
        {{ ref('stg_test_profiles') }} pr2
        join {{ source('deel_public', 'contract') }} c_cr
            on c_cr.creator_id = pr2.test_profile_id
    {% if is_incremental() %}
        where c_cr._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}

    union all

    select
        distinct
        c_con.oid as test_contract_oid,
        c_con.id as test_contract_id,
        'Contracts tied to test contractor profile' as source,
        c_con._fivetran_synced as updated_at
    from
        {{ ref('stg_test_profiles') }} gs
        join {{ source('deel_public', 'contract') }} c_con
            on c_con.contractor_id = gs.test_profile_id
    {% if is_incremental() %}
        where c_con._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}

    union all

    select
        distinct
        c_t.oid as test_contract_oid,
        c_t.id as test_contract_id,
        'Contracts tied to test teams' as source,
        c_t._fivetran_synced as updated_at
    from
        {{ ref('stg_test_teams') }} tt
        join {{ source('deel_public', 'contract') }} c_t
            on c_t.team_id = tt.test_team_id
    {% if is_incremental() %}
        where c_t._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}

    union all

    select
        distinct
        c_le.oid as test_contract_oid,
        c_le.id as test_contract_id,
        'Contracts tied to test legal entity' as source,
        c_le._fivetran_synced as updated_at
    from
        {{ ref('stg_test_legal_entities') }} le
        join {{ source('deel_public', 'contract') }} c_le
            on c_le.client_legal_entity_id = le.test_legal_entity_id
    {% if is_incremental() %}
        where c_le._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}
)