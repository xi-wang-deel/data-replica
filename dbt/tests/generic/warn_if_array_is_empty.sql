{% test warn_if_array_is_empty(model, column_name) %}

    {{ config(severity = 'warn') }}

    with validation as (
        select
           array_size( {{ column_name }} ) as elements_in_array
        from {{ model }}
    ),

    validation_errors as (
        select
            elements_in_array
        from validation
        where elements_in_array = 0
    )

    select *
    from validation_errors

{% endtest %}
