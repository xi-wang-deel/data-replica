-- vitally_notes_api.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'note_id',
    tags = ['hourly']
  )
}}

with vitally_notes as (
    select *
    from {{ ref('stg_vitally_deel__notes') }}
),

vitally_accounts as (
    select *
    from {{ ref('stg_vitally_deel__accounts') }}
    where organization_id is not null
),

vitally_admins as (
    select *
    from {{ ref('stg_vitally_deel__admins') }}
),

vitally_categories as (
    select *
    from {{ ref('stg_vitally_deel__category') }}
),

final as (
    select
        -- IDs
        vn.note_id,
        vn.account_id,
        vac.organization_id,
        vn.category_id,
        vn.assignee_id,

        -- Strings
        vn.vitally_link,
        vad.email as assignee_email,
        vn.title,
        vn.description,
        vcat.name as category_name,
        vn.stage,
        vn.false_handoff_reason,

        -- Numbers
        vn.number_of_eors,

        -- Dates
        vn.offboarding_date,
        vn.due_date,
        vn.completed_date,

        -- Timestamps
        vn.created_at,
        vn.tags
    from vitally_notes as vn
        left join vitally_admins as vad
            on vad.user_id = vn.assignee_id
        left join vitally_accounts as vac
            on vac.account_id = vn.account_id
        left join vitally_categories as vcat
            on vcat.category_id = vn.category_id
    where vn.archived_at is null -- remove archived notes and tasks from fact table
)

select *
from final
