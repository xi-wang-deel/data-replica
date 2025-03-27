-- dim_deel_engage_career_framework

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
        role_card_id,
        organization_id,
        career_path_name,
        career_path_created_at,
        career_framework_name,
        role_card_group_id,
        career_framework_created_at,
        career_leveling_structure_name,
        career_leveling_structure_created_at
    from {{ ref('int_deel_engage_career_framework') }}
)

select * from final
