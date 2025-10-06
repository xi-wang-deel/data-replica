-- dim_deel_engage_resources

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        linked_resource_id,
        linkable_id,
        resourceable_id,
        created_by_company_user_id,
        company_id,
        duplicated_from_id,
        linkable_type,
        resourceable_type,
        is_mandatory,
        created_at,
        updated_at,
        deleted_at,
    from {{ ref('stg_deel_engage__linked_resources') }}
)

select * from final
