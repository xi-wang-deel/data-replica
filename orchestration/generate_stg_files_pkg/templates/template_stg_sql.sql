-- {{ model_name }}

{{ '{{' }}
  config(
    materialized = 'view',
    schema = '{{ target_schema }}',
    tags = ['{{ model_tag }}']
  )
{{ '}}' }}

with final as (
    select
    {%- set last_category = categories_with_columns | last %}
    {%- for category, columns in categorized_columns.items() %}
        -- {{ category }}
        {%- for column in columns %}
        {{ column.COLUMN_NAME | lower }}{% if not (category == last_category and loop.last) %},{% endif %}
        {%- endfor %}
{{ '' }}
    {%- endfor %}
    from {{ '{{' }} source('{{ schema_name }}', '{{ table_name }}') {{ '}}' }}
    {%- if filter_fivetran_deleted == True %}
    where _fivetran_deleted = false
    {%- endif %}
)

select *
from final
