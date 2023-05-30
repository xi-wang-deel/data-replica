-- stg_vitally_deel__notes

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
        category_id,
        author_id as assignee_id,
        'https://deel.vitally.io/work/team/notes/' || note_id as vitally_link,

        -- Strings
        trim(regexp_replace(subject, '[^[:ascii:]]')) as title, -- remove emojis
        note as description,
        trim(traits_casted['vitally.custom.stage']::varchar) as stage,
        array_to_string(traits['vitally.custom.falseHandoffReason']::array, ', ') as false_handoff_reason,

        -- Numerics
        traits_casted['vitally.custom.ofEoRsMovingToEntity']::numeric as number_of_eors,

        -- Booleans
        traits_casted['vitally.custom.declinedQbrMeeting']::boolean as is_qbr_declined,

        -- Dates
        traits_casted['vitally.custom.offBoardingDate']::date as offboarding_date,
        note_date as due_date,
        iff(note_date <= current_date, note_date, null) as completed_date,

        -- Timestamps
        created_at,
        updated_at,
        archived_at,
        dbt_updated_at,

        -- JSON
        traits_casted as traits,
        trim(trim(replace(trim(regexp_replace(tags, '[^[:ascii:]]')), '","', ', '), '"[]')) as tags -- remove emojis and quotations to create a list of strings by comma
    from notes_casted
)

select *
from final
