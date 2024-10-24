-- dim_deel_engage_role_card_groups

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
        role_card_group_id,
        company_id,
        role_card_group_name,
        role_card_group_position,
        created_at,
        updated_at
    from {{ ref('stg_deel_engage__role_card_groups') }}
)

select * from final
