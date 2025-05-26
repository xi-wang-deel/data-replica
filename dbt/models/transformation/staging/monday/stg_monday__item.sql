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
        creator_id,
        _fivetran_deleted
    from {{ source('monday', 'item') }}
    where _fivetran_deleted = false or (_fivetran_deleted = true and board_id = '1726473154')
)

select *
from final
