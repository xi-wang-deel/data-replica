-- no_nulls_or_empty_columns.sql

/*
    This generic test checks for rows with any NULLs or empty values for text columns.
    For non-text columns, it only checks for NULL.
    You can it as a model test in the YML files, like in the yml file "stg_google_sheets_deel__paygroup_managed_payroll_input.yml"
*/

{% test no_nulls_or_empty_columns(model) %}


{%- set columns = adapter.get_columns_in_relation(model) -%}
{%- set checks = [] -%}

{%- for col in columns -%}
  {%- set col_name = col.name %}
  {%- set data_type = col.data_type | lower %}

  {# For string-like columns: check both NULL and empty string after trim #}
  {%- if 'char' in data_type or 'text' in data_type or 'string' in data_type -%}
    {%- do checks.append(col_name ~ " IS NULL OR TRIM(" ~ col_name ~ ") = ''") -%}

  {# For non-string columns: just check NULL #}
  {%- else -%}
    {%- do checks.append(col_name ~ " IS NULL") -%}
  {%- endif -%}
{%- endfor -%}

select *
from {{ model }}
where {{ checks | join(' or ') }}

{% endtest %}
