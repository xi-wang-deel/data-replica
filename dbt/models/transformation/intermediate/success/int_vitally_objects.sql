-- int_vitally_objects

{{
  config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'vitally_object_id',
    tags = ['hourly']
  )
}}

with tasks as (
    select *
    from {{ ref('stg_vitally_deel__tasks') }}
),

notes as (
    select *
    from {{ ref('stg_vitally_deel__notes') }}
),

tasks_and_notes_union as (
    select
        task_id as vitally_object_id,
        account_id,
        category_id,
        assignee_id,
        'task' as type,
        vitally_link,
        title,
        description,
        project_name,
        null as stage,
        null as false_handoff_reason,
        null as number_of_eors,
        null as is_qbr_declined,
        null as offboarding_date,
        due_date,
        completed_date,
        created_at,
        archived_at,
        tags
    from tasks

    union all -- union the tasks and notes into a single source.

    select
        note_id as vitally_object_id,
        account_id,
        category_id,
        assignee_id,
        'note' as type,
        vitally_link,
        title,
        description,
        null as project_name,
        stage,
        false_handoff_reason,
        number_of_eors,
        null as is_qbr_declined,
        offboarding_date,
        due_date,
        completed_date,
        created_at,
        archived_at,
        tags
    from notes
),

final as (
    select *
    from tasks_and_notes_union
    where
        category_id not in ( -- This filter is for removing categories that are not needed for Analysis:
            'a4f854f9-3f6d-45d5-b1c0-b14132bdb368', -- SMS
            '53399d29-56d0-48ca-a529-b36ee73e240c', -- Call
            'ee08d873-3c46-4e04-8d29-614f00d4a9b6', -- CS Led Expansion (CS managed)
            '06f48e18-160a-4b20-b013-9bf86aa0dc37', -- PTO
            '685ff14d-b97e-4324-856f-4dbc3aee64b5', -- Internal Survey
            '03073311-11e4-4f88-b5e2-bf64566a3ce8', -- AM Assigned
            '7655ded0-490f-4a80-a735-c801c0fe32a5', -- CS Expansion Opp (AE managed)
            '9aa258e4-740b-4121-8df0-a0015be0fffe'  -- Intercom Chat
        )
        and title not in ('Call', 'Email') -- This filter removes where title equals 'Call' or 'Email'
        and not (title like any ( -- This filter is for removing Tasks and Notes that contain the following strings in the title:
            '%[Outreach]%',
            '%[Call]%',
            '%[No Answer]%',
            '%Google Meet%',
            '%LinkedIn%',
            '%Zoom%',
            '%SDR Notes%',
            '%Dialpad Call%',
            '%Outbound call (completed)%',
            '%Gated Asset Download%',
            '%Live Onboarding Webinars%',
            '%Live Webinars Hosted by Onboarding%'
        ))
)

select *
from final
