-- deel_hr_hris_teams.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly'],
    )
}}

with final as (
    select
        hris_team_id,
        hris_org_structure_id,
        parent_id,
        external_id,
        hris_team_name,
        _fivetran_synced,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__hris_teams') }}
)

select * from final
