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
    where
        archived_at is null
        and account_id not in ( -- removing ignored/deleted accounts
            '56b7fdbe-01d3-4edd-a939-d44ccb2938f2', -- org: 84539
            'bcaab801-b2cb-4405-8eb5-27d29ad2ebcf', -- org: 82065
            '6939e277-dae8-4eae-8146-13e47e6da103', -- org: 81855
            '89678564-c719-4834-b204-49e0e665765e', -- org: 74935
            '01e28171-58b9-45f6-80c2-0bd866d19f15', -- org: 57214
            '10bcf189-fc6a-4cad-8508-3dbc8bf19c5c', -- org: 35425
            '0d4c9ce5-ba48-455c-bb9f-9e85cf0fa040', -- org: 32655
            'a9fc6514-2f8c-4a5e-85b1-61254e0bef81', -- org: 8403
            '5536b00b-ed67-4af7-b1bb-6c70254c64ab', -- org: 5489
            '5586c1a1-bd78-427f-8314-fbdc5a5922eb', -- org: 5489
            '20706f29-9893-487d-825f-f9a58d94ef6d' -- org: 23993
        )
)

select *
from final
