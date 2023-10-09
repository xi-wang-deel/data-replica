-- vitally_notes_api.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'note_id',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with vitally_notes as (
    select *
    from {{ ref('stg_vitally_deel__notes') }}
),

vitally_accounts as (
    select
        account_id,
        organization_id
    from {{ ref('stg_vitally_deel__accounts') }}
    where organization_id is not null
),

vitally_admins as (
    select
        user_id,
        email
    from {{ ref('stg_vitally_deel__admins') }}
),

vitally_categories as (
    select
        category_id,
        name
    from {{ ref('stg_vitally_deel__category') }}
),

final as (
    select
        -- IDs
        vn.note_id,
        vn.account_id,
        vac.organization_id,
        vn.note_category_id,
        vn.note_assignee_id,

        -- Strings
        vn.note_vitally_link,
        vad.email as note_assignee_email,
        vn.note_subject,
        vn.note_description,
        vcat.name as note_category_name,
        vn.note_stage,
        vn.note_false_handoff_reason,
        vn.note_integrations_recommended,
        vn.note_outcome,

        -- Numbers
        vn.note_number_of_eors,

        -- Booleans
        vn.is_note_qbr_declined,

        -- Dates
        vn.note_offboarding_date,
        vn.note_due_date,
        vn.note_completed_date,

        -- Timestamps
        vn.note_created_at,
        vn.note_tags
    from vitally_notes as vn
        left join vitally_admins as vad
            on vad.user_id = vn.note_assignee_id
        left join vitally_accounts as vac
            on vac.account_id = vn.account_id
        left join vitally_categories as vcat
            on vcat.category_id = vn.note_category_id
)

select *
from final
