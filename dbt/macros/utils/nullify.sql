{%- macro nullify(column_name) -%}

    nullif(trim({{ column_name }}), '')

{%- endmacro -%}