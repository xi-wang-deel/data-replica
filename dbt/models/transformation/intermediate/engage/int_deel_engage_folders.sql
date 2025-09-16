-- int_deel_engage_folders.sql
{{ config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'folder_item_id',
    tags = ['daily', 'engage']
) }}

with
folder_items as (
    select *
    from {{ ref('stg_deel_hr_suite__folder_items') }}
),

folders as (
    select *
    from {{ ref('stg_deel_hr_suite__folders') }}
),

joined as (
    select
        -- Primary Key
        folder_items.folder_item_id,

        folders.folder_id,
        folders.organization_id,
        folder_items.item_id,

        -- Item Information from folder_items
        folder_items.type_slug as item_type_slug,
        folder_items.created_by_hris_organization_user_id as item_created_by_user_id,

        -- Folder Information from folders
        folders.title as folder_title,
        folders.description as folder_description,
        folders.created_by_hris_organization_user_id as folder_created_by_user_id,

        -- Timestamps
        folder_items.created_at as item_created_at,
        folders.created_at as folder_created_at

    from folder_items
        left join folders
            on folder_items.folder_id = folders.folder_id
)

select *
from joined
