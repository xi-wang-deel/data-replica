{#
    Instruction:

    day_of_week_iso:
        This macro returns ISO day of week for given timestamp

    datediff_hours_excluding_weekends:
        This macro returns number of seconds between two timestamps, ignoring weekends. There are couple of scenarios we need to take into consideration:
            1) Start and end are in the same week, Monday - Friday
            2) Start is during weekend, end is Monday - Friday
            3) Start is Monday - Friday, end is during weekend
            4) Start and end are during the same weekend (result will be 0)
            5) Start and end are during different weekends

    Input: start_timestamp, end_timestamp
    Result: datediff in seconds
 #}

{% macro datediff_seconds_excluding_weekends(start_date, end_date) %}
    {% set start_date_day_of_week = day_of_week_iso(start_date) %}
    {% set end_date_day_of_week = day_of_week_iso(end_date) %}

    case
        when {{ start_date_day_of_week }} not in (6, 7)
            and {{ end_date_day_of_week }} not in (6, 7)
        then datediff('second', {{ start_date }}, {{ end_date }}) - datediff('week', {{ start_date }}, {{ end_date }}) * 172800


        when {{ start_date_day_of_week }} in (6, 7)
            and {{ end_date_day_of_week }} not in (6, 7)
        then datediff(second, dateadd(hour, 24, last_day({{ start_date }}, 'week')), {{ end_date }}) - (datediff('week', {{ start_date }}, {{ end_date }}) - 1) * 172800


        when {{ start_date_day_of_week }} not in (6, 7)
            and {{ end_date_day_of_week }} in (6, 7)
        then datediff(second, {{ start_date }}, dateadd(hour, -24, last_day({{ end_date }}, 'week'))) - datediff('week', {{ start_date }}, {{ end_date }}) * 172800


        when {{ start_date_day_of_week }} in (6, 7)
            and {{ end_date_day_of_week }} in (6, 7)
            and date_trunc(week, {{ start_date }}) = date_trunc('week', {{ end_date }})
        then 0


        when {{ start_date_day_of_week }} in (6, 7)
            and {{ end_date_day_of_week }} in (6, 7)
            and date_trunc(week, {{ start_date }}) != date_trunc('week', {{ end_date }})
        then datediff(second, dateadd(hour, 24, last_day({{ start_date }}, 'week')), dateadd(hour, -24, last_day({{ end_date }}, 'week'))) - (datediff('week', {{ start_date }}, {{ end_date }}) - 1) * 172800
    end

{% endmacro %}