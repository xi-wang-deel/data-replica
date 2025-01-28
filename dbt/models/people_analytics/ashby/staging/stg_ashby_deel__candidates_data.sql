-- stg_ashby_deel__candidates_data

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        candidate_data_id as candidate_id,
        source_id,
        candidate_data_updated_at,
        candidate_data_created_at,
        candidate_data_name as candidate_name,
        organization_id,
        last_company_employer_id,
        resume_id,
        imported_id,
        author_id,
        follow_up_assignee_id,

        -- Strings
        origin,
        photo,
        last_company_name,
        timezone,
        sourced_from,
        credited_to,
        lifecycle_stage,
        last_position_name,

        -- Numerics

        -- Booleans
        not(do_not_contact) as is_contactable,
        may_have_open_applications as has_open_applications,
        is_anonymized,

        -- Dates
        follow_up_date,

        -- Timestamps
        added_at,
        last_enriched_at,
        last_activity_at,

        -- Semi-structured data
        phone_numbers,
        -- custom_fields,
        social_links

        -- Other

    from {{ source('shares', 'candidate_data') }}
)

select *
from final
