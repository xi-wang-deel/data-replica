{% macro exclude_internal_emails(column_name='email') -%}

    not {{ column_name }} ilike any ('%deel.com%', '%letsdeel.co%', '%deel.wtf%')

{%- endmacro %}