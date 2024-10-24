-- fact_deel_engage_company_user_role_card_levels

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
        company_user_role_card_level_id,
        role_card_id,
        role_card_level_id,
        company_user_id,
        assigned_by_company_user_id,
        should_skip_assignment_notification,
        finished_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_engage__company_user_role_card_levels') }}
)

select * from final
