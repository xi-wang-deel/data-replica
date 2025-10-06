{#
    Purpose: This macro coalesces NULLs with a future date. It expects a timestamp or a date column.

    This can be be useful when using LEAST function which returns NULL if any of the arg values is NULL
    or when doing time range-based joins on columns that are containing NULL e.g. join to a dbt snapshot model in a downstream model
    
    Usage #1: least({{ coalesce_to_infinity('closed_at') }}, {{ coalesce_to_infinity('ended_at') }})

    Usage #2: select
                dim_dates.date_day,
                snapshot_table.*
              from {{ ref('dim_dates') }} as dim_dates
              inner join {{ ref('snapshot_table') as snapshot_table
                on dim_dates.date_day >= snapshot_table._dbt_valid_from
                and dim_dates.date_day < {{ coalesce_to_infinity('snapshot_table._dbt_valid_to') }}

#}

{%- macro coalesce_to_infinity(column_name) -%}

    coalesce({{ column_name }}, '9999-12-31'::timestamp)

{%- endmacro -%}
