{% macro is_last_day_or_now(date_part) %}
    case
        when date = last_day(date, {{ date_part }}) and date_trunc({{ date_part }}, date) != date_trunc({{ date_part }}, current_date()) then 1
        when date = current_date() then 1
        else 0
    end as is_{{ date_part }}_last_day_or_now
{% endmacro %}
