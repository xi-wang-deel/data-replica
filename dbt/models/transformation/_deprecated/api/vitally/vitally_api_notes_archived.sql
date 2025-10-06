{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_vitally',
    tags = ['vitally_api'],
    unique_key = 'note_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    enabled = false
  )
}}


-- noqa: disable=L057
-- noqa: disable=RF03,RF01
select distinct
    nullif(id, '') as note_id,
    nullif(accountid, '') as accountid,
    nullif(categoryid, '') as category_id,
    nullif(authorid, '') as author_id,
    nullif(organizationid, '') as organization_id,
    nullif(externalid, '') as external_id,
    nullif(notedate, '') as note_date,
    nullif(subject, '') as subject,
    nullif(note, '') as note,
    nullif(archivedat, '')::timestamp_tz as archived_at,
    parse_json(nullif(tags, '')) as tags,
    parse_json(replace(nullif(traits, ''), 'None', 'null')) as traits,
    nullif("VITALLY.CUSTOM.INTERNALPARTICIPANTS", '') as internal_participants,
    nullif("VITALLY.CUSTOM.OFEORSMOVINGTOENTITY", '')::int as ofeors_moving_to_entity,
    nullif(createdat, '')::timestamp_tz as created_at,
    nullif(updatedat, '')::timestamp_tz as updated_at,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_notes_archived') }}
