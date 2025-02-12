-- int_vitally_objects

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    unique_key = 'vitally_object_id',
    enabled = false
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
        task_category_id as category_id,
        task_assignee_id as assignee_id,
        'task' as type,
        task_vitally_link as vitally_link,
        task_name as title,
        task_description as description,
        project_name,
        null as stage,
        null as false_handoff_reason,
        null as number_of_eors,
        null as is_qbr_declined,
        null as offboarding_date,
        task_due_date as due_date,
        task_completed_date as completed_date,
        task_created_at as created_at,
        task_tags as tags
    from tasks

    union all -- union the tasks and notes into a single source.

    select
        note_id as vitally_object_id,
        account_id,
        note_category_id as category_id,
        note_assignee_id as assignee_id,
        'note' as type,
        note_vitally_link as vitally_link,
        note_subject as title,
        note_description as description,
        null as project_name,
        note_stage as stage,
        note_false_handoff_reason as false_handoff_reason,
        note_number_of_eors as number_of_eors,
        is_note_qbr_declined as is_qbr_declined,
        note_offboarding_date as offboarding_date,
        note_due_date as due_date,
        note_completed_date as completed_date,
        note_created_at as created_at,
        note_tags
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
