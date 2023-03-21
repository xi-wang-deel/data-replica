{% set schemas = dbt_utils.get_column_values(
        table= source('raw_information_schema', 'tables'),
        column='table_schema',
        where="table_schema ilike 'sorted_%'"
    )
%}

with fivetran_tables as (
{% for schema in schemas %}
    select
        max(done) as max_date,
        '{{ schema }}' as schema_name
    from raw.{{ schema }}.fivetran_audit a
    {% if loop.index != schemas|length %}
        union all
    {% endif %}
{% endfor %}
)
select
    max_date::date as sync_day,
    date_part(hour, max_date) as sync_hour,
    current_timestamp
from
    fivetran_tables
where
    sync_day != current_date
    and max_date = (select max(max_date) from fivetran_tables)