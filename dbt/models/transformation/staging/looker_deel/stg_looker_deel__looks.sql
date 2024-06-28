-- stg_looker_deel__looks.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        id as look_id,

        -- IDs
        model_id,
        query_id,
        folder_id,
        user_id as look_creator_id,
        content_metadata_id,


        -- strings
        title as look_title,
        description as look_description,
        model_label,



        -- Numerics
        favorite_count,
        view_count,

        -- Booleans
        can_destroy,
        can_schedule,
        can_move,
        public as is_public,
        can_run,
        can_create,
        can_update,
        can_copy,
        can_index,
        can_render,
        can_show,
        can_download,



        -- timestamps
        created_at,
        last_accessed_at,
        _fivetran_synced

        -- Semi-structured Data



    from {{ source('looker', 'look') }}
    where _fivetran_deleted = false
)

select *
from final
