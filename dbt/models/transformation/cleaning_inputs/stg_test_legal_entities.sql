{{ config(
    materialized = "incremental",
    schema = "dbt_cleaning_inputs",
    tags = ["hourly", "test_prod_data"],
    unique_key = "composite_key",
    on_schema_change = "sync_all_columns"
) }}

with main as (
    select distinct
        le.id as test_legal_entity_id,
        le.name as test_legal_entity_name,
        'Legal entity created by test profile ID' as source,
        le._fivetran_synced as updated_at
    from
        {{ ref('stg_test_profiles') }} pr
        join {{ source('deel_public', 'legalentities') }} le
            on le.creatorid = pr.test_profile_id
    {% if is_incremental() %}
        where le._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}

    union all

    select distinct
        le.id as test_legal_entity_id,
        le.name as test_legal_entity_name,
        'Legal entity linked to test organization' as source,
        le._fivetran_synced as updated_at
    from
        {{ ref('stg_test_organizations') }} org
        join {{ source('deel_public', 'legalentities') }} le
            on le.organizationid = org.test_org_id
    {% if is_incremental() %}
        where le._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}
)

select
    test_legal_entity_id,
    test_legal_entity_name,
    source,
    updated_at,
    test_legal_entity_id || '-' || source as composite_key
from main
