-- stg_vitally_deel__notes.sql

{{
  config(
    materialized = 'view',
    schema = 'vitally_deel',
    tags = ['hourly'],
  )
}}

with notes_casted as (
    select
        *,
        parse_json(replace(traits::variant, 'None', 'null')) as traits_casted
    from {{ ref('vitally_api_notes_active_or_archived') }}
),

final as (
    select
        -- IDs
        note_id,
        accountid as account_id,
        category_id as note_category_id,
        author_id as note_assignee_id,

        -- Strings
        'https://deel.vitally.io/work/team/notes/' || note_id as note_vitally_link,
        trim(regexp_replace(subject, '[^[:ascii:]]')) as note_subject,
        note as note_description,
        trim(traits_casted['vitally.custom.stage']::varchar) as note_stage,
        array_to_string(
            traits['vitally.custom.falseHandoffReason']::array, ', '
        ) as note_false_handoff_reason,
        array_to_string(
            traits['vitally.custom.integrationsRecommended']::array, ', '
        ) as note_integrations_recommended,
        traits[
            'vitally.custom.outcome'
        ]::varchar as note_outcome,
        traits[
            'vitally.custom.reasonForDropInSaaS'
        ]::varchar as note_saas_drop_reason,
        traits[
            'vitally.custom.detailedReasonDropInSaaSRevenue'
        ]::varchar as note_saas_drop_reason_detail,

        -- Numerics
        traits_casted[
            'vitally.custom.ofEoRsMovingToEntity'
        ]::numeric as note_number_of_eors,

        -- Booleans
        dayofweek(current_date) not in (0, 7) as is_current_date_weekday,
        traits_casted[
            'vitally.custom.declinedQbrMeeting'
        ]::boolean as is_note_qbr_declined,

        -- Dates
        note_date as note_due_date,
        iff(note_date <= current_date, note_date, null) as note_completed_date,
        traits_casted[
            'vitally.custom.offBoardingDate'
        ]::date as note_offboarding_date,

        -- Timestamps
        created_at as note_created_at,
        updated_at as note_updated_at,
        archived_at as note_archived_at,
        dbt_updated_at,

        -- JSON
        traits_casted as traits,
        -- remove emojis and quotations to create a list of strings by comma
        trim(
            trim(
                replace(
                    trim(regexp_replace(tags, '[^[:ascii:]]')), '","', ', '
                ),
                '"[]'
            )
        ) as note_tags
    from notes_casted
    where archived_at is null
)

select *
from final
