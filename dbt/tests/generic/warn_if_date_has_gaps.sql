{% test warn_if_date_has_gaps(model, column_name, partitioning_columns, date_granularity) %}

    {{ config(severity = 'warn') }}

    with date_differences as (
        select
            *,
            datediff({{ date_granularity }}, {{ column_name }}, lead({{ column_name }}) over (partition by {% for column in partitioning_columns -%}
                                                                                                {{ column }} {%- if not loop.last %}, {%- endif %}
                                                                                            {%- endfor %} order by {{ column_name }})) as difference_in_date_units
        from {{ model }}
        qualify difference_in_date_units is not null
        -- Only count instances when the difference in days is more than 1, as that is a gap
        and difference_in_date_units > 1
    )

    select
        -- List all the columns from partitioning_columns
        {%- for column in partitioning_columns %}
           {{ column }} {% if not loop.last %}, {% endif %}
        {%- endfor -%},

        max(difference_in_date_units) as max_difference_in_date_units
    from date_differences
    {{ dbt_utils.group_by( n = partitioning_columns | length) }}

{% endtest %}
