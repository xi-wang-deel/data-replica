{{
  config(
    materialized = 'view',
    schema = 'vitally',
    tags = ['vitally', 'vitally_api'],
  )
}}

select
    -- IDs
    note_id,
    accountid as account_id,
    category_id,
    author_id as assignee_id,
    organization_id,
    external_id,
    'https://deel.vitally.io/work/team/notes/' || note_id as vitally_link,

    -- Strings
    subject as title,
    note as description,
    internal_participants,
    ofeors_moving_to_entity,

    -- Numerics

    -- Booleans

    -- Dates
    note_date as due_date,
    iff(note_date <= current_date, note_date, null) as completed_at,

    -- Timestamps
    created_at,
    updated_at,
    dbt_updated_at,

    -- JSON
    trim(regexp_replace(tags, '[^[:ascii:]]')) as tags
from {{ ref('vitally_api_notes') }}
