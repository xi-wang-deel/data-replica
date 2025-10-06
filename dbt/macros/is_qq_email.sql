{% macro is_qq_email(email_address) %}
    {{ email_address }} ilike '%qq.com%'
{% endmacro %}