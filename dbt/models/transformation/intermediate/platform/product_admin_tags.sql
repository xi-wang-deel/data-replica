-- product_admin_tags.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['hourly', 'product', 'tags']
) }}

select
    {{ dbt_utils.generate_surrogate_key(['et.id', 'et.profile_id', 't.id']) }} as unique_key,
    et.id,
    et.profile_id,
    et.contract_id,
    et.organization_id,
    et.creator_id,
    et.created_at as tag_assigned_at,
    t.id as tag_id,
    t.name as tag_name,
    t.description as tag_description,
    t.created_at as tag_created_at
from {{ ref('stg_deel_public__entity_tags') }} et
full outer join {{ ref('stg_deel_public__tags') }} t on t.id = et.tag_id -- outer join as there might be created tags which were not used still and we want to capture them as well
where et.deleted_at is null
