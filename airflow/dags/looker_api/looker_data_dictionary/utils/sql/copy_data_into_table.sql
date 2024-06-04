use {db}.{schema};
copy into {full_table_name}
from {staged_file}
FILE_FORMAT = (FORMAT_NAME = 'dev_raw.api.json_format_strip_array')
MATCH_BY_COLUMN_NAME='CASE_INSENSITIVE';