-- stg_test_teams
{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'test_prod_data']
) }}

with main as (
    select distinct
        tt.id as test_team_id,
        tt.name as test_team_name,
        'Team owned by test profile ID' as source,
        tt._record_merged_at::timestamp_tz as updated_at
    from
        {{ ref('stg_test_profiles') }} as pr
        inner join {{ source('deel_public_stream', 'teams') }} as tt
            on pr.test_profile_id = tt.ownerid

    union all

    select distinct
        tt.id as test_team_id,
        tt.name as test_team_name,
        'Team linked to test organization' as source,
        tt._record_merged_at::timestamp_tz as updated_at
    from
        {{ ref('stg_test_organizations') }} as org
        inner join {{ source('deel_public_stream', 'teams') }} as tt
            on org.test_org_id = tt.organizationid
)

select
    test_team_id,
    test_team_name,
    source,
    updated_at,
    test_team_id || '-' || source as composite_key
from main
