-- stg_ashby_deel__jobs_posting

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with job_description_extract as (
    select
        jp.job_posting_id,
        listagg(lf.value:text, '\n') within group
        (order by transform(regexp_substr_all(lf.path, '\\d{1,2}'), x -> to_number(x))) as job_description --noqa
    from {{ source('shares', 'job_posting') }} as jp,
        lateral flatten(input => jp.job_posting_description:content:content, recursive => true) as lf
    where lf.value:text is not null
    group by all

),


final as (
    select
        -- Primary Key

        -- IDs
        jp.location_id,
        jp.job_posting_id,
        jp.application_confirmation_email_template_id,
        jp.structured_metadata_override,
        jp.imported_id,
        jp.job_id,
        jp.organization_id,

        -- Strings
        jp.job_posting_title,
        jp.short_description,
        jp.job_posting_status,
        e.job_description,

        -- Numerics

        -- Booleans
        jp.is_listed,

        -- Dates

        -- Timestamps
        jp.job_posting_created_at,
        jp.job_posting_updated_at,
        jp.published_at,

        -- Semi-structured data
        jp.job_posting_description

        -- Other

    from {{ source('shares', 'job_posting') }} as jp
        left join job_description_extract as e
            on jp.job_posting_id = e.job_posting_id
)

select *
from final
