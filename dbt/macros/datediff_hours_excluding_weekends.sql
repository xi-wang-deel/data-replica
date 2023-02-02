{#
    Instruction:

    day_of_week_iso:
        This macro returns ISO day of week for given timestamp

    datediff_hours_excluding_weekends:
        This macro returns number of hours between two timestamps, ignoring weekends. There are couple of scenarios we need to take into consideration:
            1) Start and end are in the same week, Monday - Friday
            2) Start is during weekend, end is Monday - Friday
            3) Start is Monday - Friday, end is during weekend
            4) Start and end are during the same weekend (result will be 0)
            5) Start and end are during different weekends

    Input: start_timestamp, end_timestamp
    Result: datediff in hours with decimals
 #}


{% macro day_of_week_iso(input_date) %}

        dayofweekiso({{ input_date }})

{% endmacro %}

{% macro datediff_hours_excluding_weekends(start_date, end_date) %}
    {% set start_date_day_of_week = day_of_week_iso(start_date) %}
    {% set end_date_day_of_week = day_of_week_iso(end_date) %}

    case
        when {{ start_date_day_of_week }} not in (6, 7)
            and {{ end_date_day_of_week }} not in (6, 7)
        then datediff('minute', {{ start_date }}, {{ end_date }}) / 60 - datediff('week', {{ start_date }}, {{ end_date }}) * 48


        when {{ start_date_day_of_week }} in (6, 7)
            and {{ end_date_day_of_week }} not in (6, 7)
        then datediff(minute, dateadd(hour, 24, last_day({{ start_date }}, 'week')), {{ end_date }}) / 60 - (datediff('week', {{ start_date }}, {{ end_date }}) - 1) * 48


        when {{ start_date_day_of_week }} not in (6, 7)
            and {{ end_date_day_of_week }} in (6, 7)
        then datediff(minute, {{ start_date }}, dateadd(hour, -24, last_day({{ end_date }}, 'week'))) / 60 - datediff('week', {{ start_date }}, {{ end_date }}) * 48


        when {{ start_date_day_of_week }} in (6, 7)
            and {{ end_date_day_of_week }} in (6, 7)
            and date_trunc(week, {{ start_date }}) = date_trunc('week', {{ end_date }})
        then 0


        when {{ start_date_day_of_week }} in (6, 7)
            and {{ end_date_day_of_week }} in (6, 7)
            and date_trunc(week, {{ start_date }}) != date_trunc('week', {{ end_date }})
        then datediff(minute, dateadd(hour, 24, last_day({{ start_date }}, 'week')), dateadd(hour, -24, last_day({{ end_date }}, 'week'))) / 60 - (datediff('week', {{ start_date }}, {{ end_date }}) - 1) * 48
    end

{% endmacro %}