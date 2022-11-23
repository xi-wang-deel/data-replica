{% test warn_if_value_has_negatives(model, column_name) %}

    {{ config(severity = 'warn') }}

    with validation as (
        select
            {{ column_name }} as positive_values
        from {{ model }}
    ),

    validation_errors as (
        select
            positive_values
        from validation
        where positive_values < 0
    )

    select *
    from validation_errors

{% endtest %}
