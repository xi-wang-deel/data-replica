-- stg_monday__item.sql

{{ config(
    materialized = 'view',
    schema = 'monday',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['board_id', 'id']) }} as unique_key,
        board_id,
        id as item_id,
        parent_item_id,
        group_id,
        email,
        name as item_name,
        updated_at,
        state,
        created_at,
        creator_id
    from {{ source('monday', 'item') }}
    where _fivetran_deleted = false
)

select *
from final
