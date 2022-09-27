{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'profile_latest_id',
    tags = ['hourly', 'success']
) }}

-- Description: Table for storing latest survey results per user. Joined to vitally user data.

select
    {{ dbt_utils.surrogate_key(['b.profile_id', 'b.organization_id']) }} as profile_latest_id,
    b.profile_id,
    b.organization_id,
    sum(iff(b.question_id = 'f3VMW8jTgp2X', b.answer_value, null)) as csm_rating,
    sum(iff(b.question_id = 'vqwz8NfBUhnE', b.answer_value, null)) as obm_rating,
    sum(iff(b.question_id = 'b9wlppkhVAlu', b.answer_value, null)) as oboarding_rating,
    sum(iff(b.question_id = 'WQVFiPfuokdg', b.answer_value, null)) as team_rating,
    sum(iff(b.is_last_platform_rating, b.answer_value, null)) as platform_rating,
    max(iff(b.endpoint = 'dMKUxHlw', b.submitted_at, null)) as last_csm_csat_submitted_at,
    max(iff(b.endpoint = 'fiTacGjM', b.submitted_at, null)) as last_obm_csat_submitted_at,
    max(iff(b.endpoint = 'mgUwvsKu', b.submitted_at, null)) as last_scale_csat_submitted_at
from
    {{ ref('cs_csat_typeform_base') }} b
where
    is_last_submission = true
group by 1, 2, 3