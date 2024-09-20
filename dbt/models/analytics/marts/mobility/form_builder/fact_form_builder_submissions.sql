-- fact_form_builder_submissions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'form_submission_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_form_builder',
    tags = ['hourly'],
  )
}}

with final as (
    select
        submi.form_submission_id,
        submi.creator_profile_public_id,
        submi.form_revision_id,
        submi.organization_public_id,
        revis.form_id,
        submi.status,
        submi.created_at,
        submi.updated_at
    from
        {{ ref('stg_deel_form_builder__form_submissions') }} as submi
        inner join {{ ref('stg_deel_form_builder__form_revisions') }} as revis
            on submi.form_revision_id = revis.form_revision_id
)

select *
from final
