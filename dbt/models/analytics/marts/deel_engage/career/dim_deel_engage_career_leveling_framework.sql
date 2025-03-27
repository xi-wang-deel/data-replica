-- dim_deel_engage_career_leveling_framework

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        role_card_level_id,
        organization_id,
        career_level_name,
        career_level_created_at,
        career_leveling_structure_name,
        career_leveling_structure_created_at,
        career_leveling_structure_type
    from {{ ref('int_deel_engage_career_leveling_framework') }}
)

select * from final
