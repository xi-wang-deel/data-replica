-- dim_deel_engage_career_competencies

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
        unique_key,
        competency_id,
        role_card_id,
        organization_id,
        competency_title,
        created_at,
        updated_at
    from {{ ref('int_deel_engage_career_competencies') }}
)

select * from final
