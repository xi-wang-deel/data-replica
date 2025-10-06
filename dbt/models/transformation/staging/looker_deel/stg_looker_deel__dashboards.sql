-- stg_looker_deel__dashboards.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        id as dashboard_id,

        -- IDs
        model_id,
        folder_id,
        user_id as dashboard_creator_id,
        content_metadata_id,
        slug as dashboard_slug,


        -- strings
        title as dashboard_title,
        description as dashboard_description,
        model_label,



        -- Numerics

        -- Booleans
        hidden as is_hidden,
        can_see_lookml,
        can_destroy,
        can_schedule,
        can_move,
        readonly as is_read_only,
        can_run,
        can_see_aggregate_table_lookml,
        can_create,
        can_update,
        can_copy,
        can_index,
        can_render,
        can_show,
        can_download,



        -- timestamps
        _fivetran_synced

        -- Semi-structured Data



    from {{ source('looker', 'dashboard') }}
    where _fivetran_deleted = false
)

select *
from final
