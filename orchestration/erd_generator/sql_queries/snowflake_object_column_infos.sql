select
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION
from {database}.INFORMATION_SCHEMA.COLUMNS
where TABLE_SCHEMA = '{schema}'
  and TABLE_NAME = '{node_name}'
  and (COLUMN_NAME like '%_ID'
   or COLUMN_NAME like '%_KEY'
   or COLUMN_NAME like 'PK'
    )
order by ORDINAL_POSITION
;
