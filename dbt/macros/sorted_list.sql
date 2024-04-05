{%- macro sorted_list(col, separator="', '") -%}

array_to_string(
            array_sort(
                array_unique_agg(
                    {{col}}
                )
            ),
    {{separator}}
)

{% endmacro %}