-- stg_test_legal_entities.sql

{{ config(
    materialized = "table",
    schema = "dbt_cleaning_inputs",
    tags = ["hourly", "test_prod_data"]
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

    union all

    select distinct
        id as test_legal_entity_id,
        name as test_legal_entity_name,
        'Legal entity with test in entity name' as source,
        _fivetran_synced as updated_at
    from {{ source('deel_public', 'legalentities') }}
    where name ilike '%test%'
)

select
    test_legal_entity_id,
    test_legal_entity_name,
    source,
    updated_at,
    test_legal_entity_id || '-' || source as composite_key
from main
qualify row_number() over(partition by test_legal_entity_id order by 1 desc) = 1
