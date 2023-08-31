{% test warn_if_timestamp_prior_to_value(model, column_name, value, period) %}

    {{ config(severity = 'warn') }}

    with validation as (
        select
           max( {{ column_name }} ) as max_timestamp_value
        from {{ model }}
    ),

    validation_errors as (
        select
            max_timestamp_value
        from validation
        where max_timestamp_value <  current_timestamp - interval '{{ value }} {{ period }}'
    )

    select *
    from validation_errors

{% endtest %}
