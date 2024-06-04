use {db}.{schema};
copy into {full_table_name}
from {staged_file}
FILE_FORMAT = (FORMAT_NAME = '{file_format}')
MATCH_BY_COLUMN_NAME='CASE_INSENSITIVE';