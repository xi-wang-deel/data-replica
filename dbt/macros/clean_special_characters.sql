/*
 This macro can be used to clean a string by removing special characters, replacing spaces with underscores and removing cases with multiple underscores in a row
 */
{% macro clean_special_characters(field) %}
regexp_replace(
    regexp_replace(
        replace(
            replace(
                regexp_replace({{ field }}, '[^a-zA-Z0-9/ ]', ''),
                '/', '_'
            ),
            ' ', '_'
        ),
        '_+', '_'
    ),
    '^_+|_+$', ''
)
{% endmacro %}