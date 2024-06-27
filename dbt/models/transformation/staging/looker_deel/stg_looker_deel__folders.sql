-- stg_looker_deel__folders.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        id as folder_id,

        -- IDs
        content_metadata_id,
        creator_id as folder_creator_id,
        parent_id as folder_parent_id,


        -- strings
        name as folder_name,
        case
            when folder_id = '2' then 'users'
            when folder_id = '3' then 'embed users'
            when folder_id = '4' then 'embed groups'
            when is_personal = true or is_personal_descendant = true then 'personal'
            else 'shared'
        end as folder_category,


        -- numerics
        child_count,

        -- booleans
        can_destroy,
        can_see_admin_spaces,
        is_shared_root,
        can_update,
        can_edit_content,
        can_create,
        is_embed,
        is_users_root,
        can_index,
        is_personal,
        is_embed_users_root,
        is_personal_descendant,
        is_embed_shared_root,
        can_show,
        can_move_content,
        can_save_shared_space_as_embed_user,



        -- timestamps
        created_at,
        _fivetran_synced

        -- Semi-structured Data



    from {{ source('looker', 'folder') }}
    where _fivetran_deleted = false
)

select *
from final
