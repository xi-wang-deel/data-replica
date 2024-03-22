-- query to fetch new tables and all of their columns in a json object per table

with tables_today as ( -- fetches tables newly loaded in last 1 day
    select id, table_catalog||'.'||table_schema||'.'||table_name as table_reference
    from snowflake.account_usage.table_storage_metrics
    where
        table_catalog_id in ('7')
        and table_dropped is null
        and not (lower(table_schema) like any ('%fivetran%', '%stitch_%', '%pg_test%', '%jaffle_shop%'))
        and table_created >= current_date -1
),

build_column_object as ( -- fetches columns for tables in tables_today and then formats column information as json object
    select
            table_id,
            object_construct(
                'table_id', table_id,
                'columns',
                array_agg(
                    object_construct(
                           'column_id', column_id,
                           'column_name', column_name,
                           'data_type', data_type,
                           'column_type', case when column_name = 'ID' then 'PRIMARY_KEY'  when lower(column_name) like ('%_id') then 'ID' else data_type end
                        )
                    )
                )
     as columns

    from snowflake.account_usage.columns
    where table_id in (select id from tables_today)
    group by table_id
)

select
    t.table_id,
    tt.table_reference,
    t.columns
from build_column_object as t
    left join tables_today as tt
        on tt.id = t.table_id
;
