-- dim_profile_document_submissions.sql


{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'profile_document_submissions_id',
    tags = ['daily', 'documents', 'onboarding'],
) }}

with final as (
    select
        profile_document_submissions_id,
        profile_id,
        file_id,
        file_created_at,
        profile_created_at,
        profile_type,
        requested_at,
        file_type
    from {{ ref('int_profile_document_submissions') }}
)

select * from final
