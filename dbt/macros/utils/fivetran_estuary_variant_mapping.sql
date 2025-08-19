{%- macro fivetran_estuary_variant_mapping(column_name) -%}

        case
            when {{ column_name }} is null then null
            when replace(replace({{ column_name }}::string, '{', ''), '}', '') = '' then []
            else split(replace(replace({{ column_name }}::string, '{', ''), '}', ''), ',')
        end

{%- endmacro -%}