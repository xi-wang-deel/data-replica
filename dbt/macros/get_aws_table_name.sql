{% macro get_aws_table_name(prefix, is_last_month=False) %}

{% set current_datetime = modules.datetime.datetime.now() %}

{% set current_year = current_datetime.strftime("%Y") %}
{% set current_month = current_datetime.strftime("%m") %}

{% if not is_last_month %}
{% do return(prefix ~ current_year ~ '_' ~ current_month) %}
{% endif %}

{% if current_month | int  == 1 %}
{% set current_year = current_year | int - 1 %}
{% set current_month = '12' %}
{% else %}
{% set current_month = current_month | int - 1 %}
{% endif %}

{% do return(prefix ~ current_year | string ~ '_' ~ current_month | string) %}

{% endmacro %}
