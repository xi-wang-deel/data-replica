-- stg_test_legal_entities
{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'test_prod_data']
) }}

with main as (
    select distinct
        le.id as test_legal_entity_id,
        le.name as test_legal_entity_name,
        'Legal entity created by test profile ID' as source,
        le._record_merged_at::timestamp_tz as updated_at
    from
        {{ ref('stg_test_profiles') }} as pr
        inner join {{ source('deel_public_stream', 'legalentities') }} as le
            on pr.test_profile_id = le.creatorid

    union all

    select distinct
        le.id as test_legal_entity_id,
        le.name as test_legal_entity_name,
        'Legal entity linked to test organization' as source,
        le._record_merged_at::timestamp_tz as updated_at
    from
        {{ ref('stg_test_organizations') }} as org
        inner join {{ source('deel_public_stream', 'legalentities') }} as le
            on org.test_org_id = le.organizationid
)

select
    test_legal_entity_id,
    test_legal_entity_name,
    source,
    updated_at,
    test_legal_entity_id || '-' || source as composite_key
from main
