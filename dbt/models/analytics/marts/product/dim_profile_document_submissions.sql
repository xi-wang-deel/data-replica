-- dim_profile_document_submissions.sql


{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'profile_document_submissions_id',
    tags = ['daily', 'product'],
) }}

with final as (
    select
        profile_document_submissions_id,
        profile_id,
        file_id,
        created_at,
        profile_type
    from {{ ref('int_profile_document_submissions') }}
)

select * from final
