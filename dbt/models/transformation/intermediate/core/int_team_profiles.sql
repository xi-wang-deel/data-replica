-- int_team_profiles.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_core',
    tags = ['hourly', 'core']
) }}

with team_profile as (
    select *
    from {{ ref('stg_deel_public__team_profiles') }}
),

profile as (
    select *
    from {{ ref('stg_deel_public__profile') }}
),

team as (
    select *
    from {{ ref('stg_deel_public__teams') }}
),

final as (
    select distinct
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['team_profile.profile_id','team_profile.team_id','team.organization_id']) }} as unique_key,
        team_profile.profile_id,
        team_profile.team_id,
        team.organization_id,

        -- Strings
        team_profile.role,
        team_profile.approver,
        profile.name,
        profile.email,

        -- Booleans
        team_profile.has_item_approver,
        team_profile.has_item_adjuster,

        -- Timestamps
        team_profile._fivetran_deleted,
        team_profile._fivetran_synced

    from
        team_profile
        left join profile
            on team_profile.profile_id = profile.profile_id
        left join team
            on team_profile.team_id = team.team_id
)

select *
from final
