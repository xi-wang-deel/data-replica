-- stg_looker_deel__folders.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with recursive folder_hierarchy as (--CTE to create the folder directory full path
    select
        id as folder_id,
        parent_id as folder_parent_id,
        name as folder_name,
        name as full_path
    from {{ source('looker', 'folder') }}
    where parent_id is null -- start with the root folders

    union all

    select
        f.id as folder_id,
        f.parent_id as folder_parent_id,
        f.name as folder_name,
        concat(p.full_path, '/', f.name) as full_path
    from {{ source('looker', 'folder') }} as f
        inner join folder_hierarchy as p
            on f.parent_id::string = p.folder_id::string
),

final as (
    select

        -- Primary Key
        f.id as folder_id,

        -- IDs
        f.content_metadata_id,
        f.creator_id as folder_creator_id,
        f.parent_id as folder_parent_id,


        -- strings
        f.name as folder_name,
        case
            when f.id = '2' then 'users'
            when f.id = '3' then 'embed users'
            when f.id = '4' then 'embed groups'
            when f.is_personal = true or f.is_personal_descendant = true then 'personal'
            else 'shared'
        end as folder_category,
        fh.full_path as folder_path,


        -- numerics
        f.child_count,

        -- booleans
        f.can_destroy,
        f.can_see_admin_spaces,
        f.is_shared_root,
        f.can_update,
        f.can_edit_content,
        f.can_create,
        f.is_embed,
        f.is_users_root,
        f.can_index,
        f.is_personal,
        f.is_embed_users_root,
        f.is_personal_descendant,
        f.is_embed_shared_root,
        f.can_show,
        f.can_move_content,
        f.can_save_shared_space_as_embed_user,



        -- timestamps
        f.created_at,
        f._fivetran_synced

        -- Semi-structured Data



    from {{ source('looker', 'folder') }} as f
        left join folder_hierarchy as fh
            on f.id::string = fh.folder_id::string
    where f._fivetran_deleted = false
)

select *
from final
