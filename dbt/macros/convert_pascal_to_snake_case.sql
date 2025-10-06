{% macro convert_pascal_to_snake_case(input_string) %}
    lower(regexp_replace({{ input_string }}, '([a-z])([A-Z])', '\\1_\\2'))
{% endmacro %}
