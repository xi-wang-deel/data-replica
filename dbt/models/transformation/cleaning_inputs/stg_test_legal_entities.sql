-- stg_test_legal_entities.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_cleaning_inputs',
    tags = ['hourly', 'test_prod_data']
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

    select
        legal_entity_id as test_legal_entity_id,
        name as test_legal_entity_name,
        'Legal entity created as a payroll test' as source,
        _fivetran_synced as updated_at
    from {{ ref('stg_deel_public__legal_entities') }}
    where legal_entity_id  in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
)

select
    test_legal_entity_id,
    test_legal_entity_name,
    source,
    updated_at,
    test_legal_entity_id || '-' || source as composite_key
from main
