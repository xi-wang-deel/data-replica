-- dim_deel_engage_ats_job_postings

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats','engage']
) }}

with final as (
    select
        job_postings_id,
        created_by_hris_organization_user_id,
        updated_by_hris_organization_user_id,
        organization_id,
        application_form_id,
        job_id,
        status_enum,
        published_at,
        title,
        richtext_description,
        is_visible_on_career_page,
        is_compensation_visible,
        deleted_at,
        created_at
    from {{ ref('stg_deel_ats__job_postings') }}
    where status_enum = 'PUBLISHED'

)

select *
from final
