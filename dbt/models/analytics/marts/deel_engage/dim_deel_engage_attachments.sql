-- dim_deel_engage_attachments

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
        attachment_id,
        attachable_id,
        created_by_hris_organization_user_id,
        attachment_type_slug,
        file_name,
        file_content_type,
        file_key,
        attachable_type,
        created_at,
        updated_at,
    from {{ ref('stg_deel_hr_suite__attachments') }}
)

select * from final
