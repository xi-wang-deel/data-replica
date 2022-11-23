{% test warn_if_date_has_gaps(model, column_name, partitioning_columns) %}

    {{ config(severity = 'warn') }}

    with date_differences as (
        select
            *,
            datediff('day', {{ column_name }}, lead({{ column_name }}) over (partition by {% for column in partitioning_columns -%}
                                                                                                {{ column }} {%- if not loop.last %}, {%- endif %}
                                                                                            {%- endfor %} order by {{ column_name }})) as difference_in_days
        from {{ model }}
        qualify difference_in_days is not null
        -- Only count instances when the difference in days is more than 1, as that is a gap
        and difference_in_days > 1
    )

    select
        -- List all the columns from partitioning_columns
        {%- for column in partitioning_columns %}
           {{ column }} {% if not loop.last %}, {% endif %}
        {%- endfor -%},

        max(difference_in_days) as max_difference_in_days
    from date_differences
    {{ dbt_utils.group_by( n = partitioning_columns | length) }}

{% endtest %}
