-- stg_monday__column_value

{{ config(
    materialized = 'table',
    schema = 'monday',
    tags = ['bi_daily']
  )
}}

with base_column_values as (
    select
        it.id as item_id,
        it."board/id" as board_id,
        col_value.value:id::varchar as column_id,
        col_value.value:value::varchar as column_value,
        col_value.value:text::varchar as column_text,
        col_value.value:type::varchar as column_type,
        col_value.value:column:title::varchar as column_title
    from {{ source('monday_stream', 'items') }} as it,
        lateral flatten(input => it.column_values) as col_value
    where
        (it."_meta/op" != 'd' or it."_meta/op" is null)
        or (it."_meta/op" = 'd' and it."board/id" = 1726473154)
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['board_id', 'column_id', 'item_id']) }} as unique_key,
        board_id,
        item_id,
        column_id,
        column_value,
        column_text,
        column_title,
        column_type
    from base_column_values
)

select *
from final
