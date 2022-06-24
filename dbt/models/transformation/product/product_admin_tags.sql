{{ config(
    materialized = "table",
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select et.id,
       et.profile_id,
       et.contract_id,
       et.organization_id,
       et.creator_id,
       et.created_at as tag_assigned_at,
       t.id as tag_id,
      --t.name as tag_name,
       t.description as tag_description,
       t.created_at as tag_created_at
from {{ active_snapshot('entity_tags_snapshot') }} et
full outer join {{ active_snapshot('tags_snapshot') }} t on t.id = et.tag_id -- outer join as there might be created tags which were not used still and we want to capture them as well
where et.deleted_at is null