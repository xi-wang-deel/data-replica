-- dim_deel_engage_surveys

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
        survey_id,
        versioned_survey_id,
        organization_id,
        survey_title,
        survey_description,
        repetition_rrule_string,
        answering_starts_rrule_string,
        submitting_deadline_rrule_string,
        type_slug as survey_type,
        created_by_hris_organization_user_id,
        created_date,
        published_date,
        published_at,
        last_edit_at,
        created_at,
        updated_at,
        closed_at,
        due_at
    from {{ ref('stg_deel_hr_suite__surveys') }}
)

select * from final
