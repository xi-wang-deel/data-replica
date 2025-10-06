-- This macro tests if a column is immutable_true. This means that once a value is set to true, it cannot be set to false again.
{% test test_immutable_true(model, column_name, organization_column, date_column) %}

{{ config(severity = 'warn') }}

with base as (
    select
        {{ organization_column }} as org_id,
        {{ date_column }} as date_val,
        {{ column_name }} as current_value,
        lag({{ column_name }}) over (partition by {{ organization_column }} order by {{ date_column }}) as previous_value
    from {{ model }}
),

validation_errors as (
    select *
    from base
    where current_value = false
      and previous_value = true
)

select *
from validation_errors

{% endtest %}