-- fact_form_builder_forms.sql

{{
  config(
    materialized = 'view',
    unique_key = 'form_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_form_builder',
    tags = ['hourly'],
  )
}}

with final as (
    select
        form_id,
        creator_profile_public_id,
        created_by,
        organization_public_id,
        has_revision,
        number_revisions,
        has_submission,
        number_submissions,
        status,
        name,
        description,
        product,
        creator_user_type,
        created_at,
        updated_at

    from {{ ref('int_form_builder__forms') }}
)

select *
from final
