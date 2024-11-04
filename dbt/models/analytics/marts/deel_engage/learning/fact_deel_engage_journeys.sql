-- fact_deel_engage_journeys

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}


with final as (
    select
        journey_id,
        company_id,
        created_by_user_id,
        draft_for_id,
        visibility_id,
        recent_editor_id,
        journey_title,
        repetition_timezone,
        repetition_frequency,
        is_template,
        is_time_based,
        is_cohort_based,
        is_self_assignment_allowed,
        created_at,
        updated_at,
        recent_edit_at,
        archived_at,
        published_at,
        repetition_starts_at
    from {{ ref('stg_deel_engage__journeys') }}
)

select * from final
