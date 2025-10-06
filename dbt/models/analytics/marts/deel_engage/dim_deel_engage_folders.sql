-- dim_deel_engage_folders.sql
{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

{{
  config(
    materialized = 'view',
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (

    select
        -- Primary Key
        folder_item_id,

        -- Foreign Keys
        folder_id,
        organization_id,
        item_id,

        -- Item Information
        item_type_slug,
        item_created_by_user_id,

        -- Folder Information
        folder_title,
        folder_description,
        folder_created_by_user_id,

        -- Timestamps
        item_created_at,
        folder_created_at

    from {{ ref('int_deel_engage_folders') }}

)

select *
from final
