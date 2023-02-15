{% test warn_if_value_over_limit(model, column_name, value_limit) %}

    {{ config(severity = 'warn') }}

    with validation as (
        select
           max( {{ column_name }} ) as max_numeric_value
        from {{ model }}
    ),

    validation_errors as (
        select
            max_numeric_value
        from validation
        where max_numeric_value > {{ value_limit }}
    )

    select *
    from validation_errors

{% endtest %}
