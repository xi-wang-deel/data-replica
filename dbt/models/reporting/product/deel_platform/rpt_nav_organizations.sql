-- rpt_nav_organizations.sql
-- TODO: delete model after new NavBar release EoQ2 2024

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_platform',
    tags = ['daily']
) }}

with top_nav_orgs as (
    select distinct organization_id
    from {{ ref('top_nav_orgs_20240313') }}
),

amplitude_orgs as (
    select distinct organization_id
    from {{ ref('int_amplitude_events') }}
    where feature = 'Navigation - New' and event_at >= '2024-02-01'
),

final as (
    select
        dim_org.*,
        iff(top_nav_orgs.organization_id is null, false, true) as was_seed_organization_used_in_survey,
        iff(amplitude_orgs.organization_id is null, false, true) as was_amplitude_organization_used_in_survey
    from {{ ref('dim_organization') }} as dim_org
        left join top_nav_orgs
            on dim_org.organization_id = top_nav_orgs.organization_id
        left join amplitude_orgs
            on dim_org.organization_id = amplitude_orgs.organization_id
)

select * from final
