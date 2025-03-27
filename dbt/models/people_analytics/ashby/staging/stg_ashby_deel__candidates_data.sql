-- stg_ashby_deel__candidates_data

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

-- This CTE extracts the LinkedIn url for the candidates
-- It's only getting the first index, as some people were filling this field with wrong data, multiple times
with linkedin_urls as (
    select
        cd.candidate_data_id as candidate_id,
        case when f.value['type'] = 'LINKEDIN' then f.value['url']::text end as linkedin_url

    from {{ source('shares', 'candidate_data') }} as cd,
        lateral flatten(input => cd.social_links) as f
    where f.value['type'] = 'LINKEDIN' and f.index = 0
),

final as (
    select
        -- Primary Key

        -- IDs
        s.candidate_data_id as candidate_id,
        s.source_id,
        s.candidate_data_updated_at,
        s.candidate_data_created_at,
        s.candidate_data_name as candidate_name,
        s.organization_id,
        s.last_company_employer_id,
        s.resume_id,
        s.imported_id,
        s.author_id,
        s.follow_up_assignee_id,

        -- Strings
        s.origin,
        s.photo,
        s.last_company_name,
        s.timezone,
        s.sourced_from,
        s.credited_to,
        s.lifecycle_stage,
        s.last_position_name,
        lu.linkedin_url,

        -- Numerics

        -- Booleans
        not(s.do_not_contact) as is_contactable,
        s.may_have_open_applications as has_open_applications,
        s.is_anonymized,

        -- Dates
        s.follow_up_date,

        -- Timestamps
        s.added_at,
        s.last_enriched_at,
        s.last_activity_at,

        -- Semi-structured data
        s.phone_numbers,
        -- custom_fields,
        s.social_links

        -- Other

    from {{ source('shares', 'candidate_data') }} as s
        left join linkedin_urls as lu
            on s.candidate_data_id = lu.candidate_id
)

select *
from final
