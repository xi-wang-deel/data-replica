{{
  config(
    materialized = 'view',
    schema = 'api_vitally',
    tags = ['vitally_api'],
    enabled = false
  )
}}

with cte_archived as (
    select
        note_id,
        accountid,
        category_id,
        author_id,
        organization_id,
        external_id,
        note_date,
        subject,
        note,
        tags,
        traits,
        internal_participants,
        ofeors_moving_to_entity,
        created_at,
        updated_at,
        archived_at,
        dbt_updated_at
    from {{ ref('vitally_api_notes_archived') }}
),

cte_active as (
    select
        vitally_api_notes.note_id,
        vitally_api_notes.accountid,
        vitally_api_notes.category_id,
        vitally_api_notes.author_id,
        vitally_api_notes.organization_id,
        vitally_api_notes.external_id,
        vitally_api_notes.note_date,
        vitally_api_notes.subject,
        vitally_api_notes.note,
        vitally_api_notes.tags,
        vitally_api_notes.traits,
        vitally_api_notes.internal_participants,
        vitally_api_notes.ofeors_moving_to_entity,
        vitally_api_notes.created_at,
        vitally_api_notes.updated_at,
        vitally_api_notes.archived_at,
        vitally_api_notes.dbt_updated_at
    from {{ ref('vitally_api_notes') }}
        left join cte_archived on vitally_api_notes.note_id = cte_archived.note_id
    where cte_archived.note_id is null
)

-- noqa: disable=L057
select
    note_id,
    accountid,
    category_id,
    author_id,
    organization_id,
    external_id,
    note_date,
    subject,
    note,
    tags,
    traits,
    internal_participants,
    ofeors_moving_to_entity,
    created_at,
    updated_at,
    archived_at,
    dbt_updated_at
from cte_active

union all

select
    note_id,
    accountid,
    category_id,
    author_id,
    organization_id,
    external_id,
    note_date,
    subject,
    note,
    tags,
    traits,
    internal_participants,
    ofeors_moving_to_entity,
    created_at,
    updated_at,
    archived_at,
    dbt_updated_at
from cte_archived
