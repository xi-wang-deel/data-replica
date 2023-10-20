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
        vitally_notes.note_id,
        vitally_notes.account_id,
        vitally_accounts.organization_id,
        vitally_notes.note_category_id,
        vitally_notes.note_assignee_id,

        -- Strings
        vitally_notes.note_vitally_link,
        vitally_admins.email as note_assignee_email,
        vitally_notes.note_subject,
        vitally_notes.note_description,
        vitally_categories.name as note_category_name,
        vitally_notes.note_stage,
        vitally_notes.note_false_handoff_reason,
        vitally_notes.note_integrations_recommended,
        vitally_notes.note_outcome,
        vitally_notes.note_saas_drop_reason,
        vitally_notes.note_saas_drop_reason_detail,

        -- Numbers
        vitally_notes.note_number_of_eors,

        -- Booleans
        vitally_notes.is_note_qbr_declined,

        -- Dates
        vitally_notes.note_offboarding_date,
        vitally_notes.note_due_date,
        vitally_notes.note_completed_date,

        -- Timestamps
        vitally_notes.note_created_at,
        vitally_notes.note_tags
    from vitally_notes
        left join vitally_admins
            on vitally_notes.note_assignee_id = vitally_admins.user_id
        left join vitally_accounts
            on vitally_notes.account_id = vitally_accounts.account_id
        left join vitally_categories
            on vitally_notes.note_category_id = vitally_categories.category_id
)

select *
from final
