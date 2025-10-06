select
    table_catalog,
    table_schema,
    table_name,
    column_name,
    data_type,
    comment,
    character_maximum_length,
    numeric_precision,
    ordinal_position
from {database}.information_schema.columns --noqa: PRS
where
    regexp_like(concat(table_catalog, '.', table_schema, '.', table_name), '{schema_table_regexp}')
    and regexp_like(column_name, '{columns_regexp}')
