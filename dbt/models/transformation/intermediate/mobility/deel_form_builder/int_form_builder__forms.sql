-- int_form_builder__forms.sql

{{
  config(
    materialized = 'table',
    unique_key = 'form_id',
    schema = 'mobility',
    tags = ['hourly']
  )
}}

with form_submissions as (
    select
        revis.form_id,
        count(distinct revis.form_revision_id) as number_revisions,
        count(distinct submi.form_submission_id) as number_submissions
    from
        {{ ref('stg_deel_form_builder__form_revisions') }} as revis
        left join {{ ref('stg_deel_form_builder__form_submissions') }} as submi
            on revis.form_revision_id = submi.form_revision_id
    group by
        1
),

profile_name as (
    select
        profile_uuid,
        name
    from {{ ref('int_profile') }}
),

final as (
    select
        forms.form_id as form_id,
        forms.creator_profile_public_id,
        profile.name as created_by,
        forms.organization_public_id,
        f_sub.form_id is not null as has_revision,
        f_sub.number_revisions,
        f_sub.number_submissions > 0 as has_submission,
        f_sub.number_submissions,
        forms.status,
        forms.name,
        forms.description,
        forms.product,
        forms.creator_user_type,
        forms.created_at,
        forms.updated_at
    from
        {{ ref('stg_deel_form_builder__forms') }} as forms
        left join form_submissions as f_sub
            on forms.form_id = f_sub.form_id
        left join profile_name as profile
            on forms.creator_profile_public_id = profile.profile_uuid
)

select *
from final
