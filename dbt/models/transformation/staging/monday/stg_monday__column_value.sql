-- stg_monday__column_value.sql

{{ config(
    materialized = 'view',
    schema = 'monday',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['board_id', 'id', 'item_id']) }} as unique_key,
        board_id,
        item_id,
        id as column_id,
        value as column_value,
        text as column_text,
        title as column_title,
        type as column_type
    from {{ source('monday', 'column_value') }}
    where _fivetran_deleted = false or (_fivetran_deleted = true and board_id = '1726473154')
)

select *
from final
