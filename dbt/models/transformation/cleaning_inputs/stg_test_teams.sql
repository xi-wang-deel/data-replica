{{ config(
    materialized = "incremental",
    schema = "dbt_cleaning_inputs",
    tags = ["hourly", "test_prod_data"],
    unique_key = "composite_key",
    on_schema_change = "sync_all_columns"
) }}

with main as (
    select distinct
        tt.id as test_team_id,
        tt.name as test_team_name,
        'Team owned by test profile ID' as source,
        tt._fivetran_synced as updated_at
    from
        {{ ref('stg_test_profiles') }} pr
        join {{ source('deel_public', 'teams') }} tt
            on tt.ownerid = pr.test_profile_id
    {% if is_incremental() %}
        where tt._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}

    union all

    select distinct
        tt.id as test_team_id,
        tt.name as test_team_name,
        'Team linked to test organization' as source,
        tt._fivetran_synced as updated_at
    from
        {{ ref('stg_test_organizations') }} org
        join {{ source('deel_public', 'teams') }} tt
            on tt.organizationid = org.test_org_id
    {% if is_incremental() %}
        where tt._fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}
)

select
    test_team_id,
    test_team_name,
    source,
    updated_at,
    test_team_id || '-' || source as composite_key
from main
