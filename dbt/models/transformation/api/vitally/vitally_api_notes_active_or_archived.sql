{{
  config(
    materialized = 'view',
    schema = 'api_vitally',
    tags = ['vitally_api'],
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
    a.note_id,
    a.accountid,
    a.category_id,
    a.author_id,
    a.organization_id,
    a.external_id,
    a.note_date,
    a.subject,
    a.note,
    a.tags,
    a.traits,
    a.internal_participants,
    a.ofeors_moving_to_entity,
    a.created_at,
    a.updated_at,
    a.archived_at,
    a.dbt_updated_at
   from {{ ref('vitally_api_notes') }} a 
   left join cte_archived b on a.note_id = b.note_id
   where b.note_id is null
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