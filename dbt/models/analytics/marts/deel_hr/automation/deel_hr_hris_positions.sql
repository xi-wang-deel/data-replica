-- deel_hr_hris_positions.sql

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
        hris_position_id,
        hris_profile_id,
        hris_team_id,
        role_id,
        is_supportive,
        created_at,
        updated_at,
        _fivetran_synced
    from {{ ref('stg_deel_public__hris_positions') }}
)

select * from final
