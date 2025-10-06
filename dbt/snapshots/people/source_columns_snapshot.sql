-- source_columns_snapshot.sql

{% snapshot source_columns_snapshot %}

{{ config(
    target_database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    target_schema = 'admin',
    unique_key = 'source',
    strategy = 'check',
    check_cols = ['column_list'],
    tags = ['daily']
) }}

-- The sources are set as ('database', 'model_name')

{%- set sources =
    [
        ('customer_analytics_reporting', 'dim_worker_contracts_source'),    
        ('customer_analytics_reporting', 'dim_worker_terminations_source'),
        ('customer_analytics_reporting', 'dim_workers_source'),
        ('customer_analytics_reporting', 'ddd_int_workers'),
        ('customer_analytics_reporting', 'ddd_int_terminations'),
        ('customer_analytics_reporting', 'ddd_int_worker_contracts')
    ]
%}

{%- for entry in sources %}
    select
        '{{ entry[1] }}' as source,
        array_agg(p.column_name) within group (order by column_name) as column_list
    from {{ entry[0] }}.INFORMATION_SCHEMA.COLUMNS as p
    where lower(table_name) = '{{ entry[1] }}'

    {%- if not loop.last %}
    union all
    {% endif %}
{%- endfor %}

{% endsnapshot %}
