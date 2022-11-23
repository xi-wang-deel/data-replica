{{
  config(
    materialized = 'view',
    schema = 'dbt_vitally',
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
    trim(regexp_replace(subject, '[^[:ascii:]]')) as title, -- remove emojis
    note as description,
    internal_participants,
    ofeors_moving_to_entity,

    -- Numerics

    -- Booleans

    -- Dates
    note_date as due_date,
    iff(note_date <= current_date, note_date, null) as completed_date,

    -- Timestamps
    created_at,
    updated_at,
    dbt_updated_at,

    -- JSON
    trim(trim(replace(trim(regexp_replace(tags, '[^[:ascii:]]')), '","', ', '),'"[]')) as tags -- remove emojis and quotations to create a list of strings by comma
from {{ ref('vitally_api_notes') }}
