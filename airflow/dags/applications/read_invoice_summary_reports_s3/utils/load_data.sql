copy into {db}.{schema}.{table_name} (
    FILE_NAME,
    CREATED_AT,
    DATA
)
from (
    select        
           METADATA$FILENAME as FILE_NAME,
           CAST(REGEXP_SUBSTR(SPLIT_PART(METADATA$FILENAME, '/', 2), '[\\d]{{4}}-[\\d]{{2}}-[\\d]{{2}}T[\\d]{{2}}:[\\d]{{2}}:[\\d]{{2}}.[\\d]{{3}}') AS TIMESTAMP_NTZ(9)) as CREATED_AT,
           -- recreating the object structure to match the on on the file excluding the rows array.
           -- Less changes needed on downstream models.
           OBJECT_CONSTRUCT('requestContext', $1:requestContext, 
                            'output', OBJECT_CONSTRUCT('limit', $1:output:limit::NUMBER, 'total', $1:output:total::NUMBER, 'offset', $1:output:offset::NUMBER, 
                            'parameters', $1:output:parameters ), 'input', $1:input) as DATA        
    from @{db}.api.S3_DATA_REPORT
    (file_format => {db}.api.json_format, PATTERN => '.*invoices_.*\\.json')
);
