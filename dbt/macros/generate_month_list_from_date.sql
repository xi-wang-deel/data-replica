{%- macro generate_month_list_from_date() -%} -- Returns list of dates formatted as - line[1]: 2024_01_01, line[2]: 2024-01-01
{% set placeholder_query %}
    select
        distinct
        dateadd('month', 1, first_day_of_month)::varchar as first_day_of_next_month, -- 2023-02-01 first day of next month
        replace(first_day_of_month::varchar, '-', '_') as first_day_of_month_string, -- Month
        first_day_of_month::varchar as first_day_of_month_date

    from analytics.utils.dim_date
    where date >= '2023-01-01'
        and date <= '2025-03-01'
    order by first_day_of_next_month
{% endset %}

    {% set list_months = run_query(placeholder_query) %}

    {{ return(list_months) }}

{% endmacro %}
