-- dim_deel_engage_role_cards

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        role_card_id,
        role_card_group_id,
        company_id,
        visibility_id,
        duplicated_from_id,
        career_leveling_framework_id,
        title,
        position,
        is_template,
        created_at,
        updated_at
    from {{ ref('stg_deel_engage__role_cards') }}
)

select * from final
