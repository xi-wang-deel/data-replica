{% macro convert_to_full_dayname(date_field) %}
    decode(extract ('dayofweek_iso', to_date({{ date_field }})),
                      1, 'Monday',
                      2, 'Tuesday',
                      3, 'Wednesday',
                      4, 'Thursday',
                      5, 'Friday',
                      6, 'Saturday',
                      7, 'Sunday')
{% endmacro %}
