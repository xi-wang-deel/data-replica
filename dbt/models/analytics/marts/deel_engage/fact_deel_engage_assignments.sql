-- fact_deel_engage_assignments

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
        unique_key,
        assignment_id,
        supplementary_assignment_id,
        company_user_id,
        user_id,
        company_id,
        organization_id,
        assignment_type,
        created_at,
        updated_at
    from {{ ref('int_deel_engage_assignments') }}
)

select * from final
