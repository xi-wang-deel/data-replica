-- int_csat_typeform_profile_latest

{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'profile_latest_id',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with int_cs_csat_typeform as (
    select *
    from {{ ref('int_csat_typeform') }}
    where
        endpoint in ('dMKUxHlw', 'fiTacGjM', 'mgUwvsKu') -- filter to only include intended surveys
        and profile_id is not null -- this output is utilize latest per profile - it does not make sense to keep null profiles for this model
),

final as (
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['profile_id', 'organization_id']) }} as profile_latest_id,
        profile_id,
        organization_id,

        -- Strings

        -- Numerics
        sum(iff(question_id = 'f3VMW8jTgp2X', answer_value, null)) as csm_rating,
        sum(iff(question_id = 'vqwz8NfBUhnE', answer_value, null)) as obm_rating,
        sum(iff(question_id = 'b9wlppkhVAlu', answer_value, null)) as oboarding_rating,
        sum(iff(question_id = 'WQVFiPfuokdg', answer_value, null)) as team_rating,
        sum(iff(is_last_platform_rating = true, answer_value, null)) as platform_rating,

        -- Booleans

        -- Dates

        -- Timestamps
        max(iff(endpoint = 'dMKUxHlw', submitted_at, null)) as last_csm_csat_submitted_at,
        max(iff(endpoint = 'fiTacGjM', submitted_at, null)) as last_obm_csat_submitted_at,
        max(iff(endpoint = 'mgUwvsKu', submitted_at, null)) as last_scale_csat_submitted_at

        -- JSON
    from int_cs_csat_typeform
    where is_last_submission = true
    group by 1, 2, 3
)

select *
from final
