-- fact_deel_engage_assignments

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
        assignment_id,
        supplementary_assignment_id,
        assignable_id,
        hris_organization_user_id,
        assignee_name,
        assignee_email,
        assigned_by_hris_organization_user_id,
        organization_id,
        assignment_type,
        created_at,
        updated_at,
        assigned_at,
        started_at,
        completed_at,
        issued_certificates
    from {{ ref('int_deel_engage_assignments') }}
)

select * from final
