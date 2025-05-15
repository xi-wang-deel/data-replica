-- macros/get_quarter_start.sql
{% macro get_quarter_start(year, quarter) %}
    {% set start_month = (quarter - 1) * 3 + 1 %}
    {{ year }}-{{ '{:02d}'.format(start_month) }}-01
{% endmacro %}
