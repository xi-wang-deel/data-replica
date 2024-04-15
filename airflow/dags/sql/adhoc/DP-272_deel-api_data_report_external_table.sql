
USE ROLE LOADER;
USE RAW.API;
USE WAREHOUSE LOADING;

CREATE OR REPLACE STAGE S3_DATA_REPORT
  URL='s3://deel-data/data_report/'
  STORAGE_INTEGRATION = S3_DEEL_DATA_INTEG;

CREATE OR REPLACE EXTERNAL TABLE RAW.API.ext_invoice_summary_reports(
    created_at timestamp as TO_TIMESTAMP(REGEXP_SUBSTR(SPLIT_PART(metadata$filename, '/', 2),'[\\d]{4}-[\\d]{2}-[\\d]{2}T[\\d]{2}:[\\d]{2}:[\\d]{2}.[\\d]{3}')),
    file_name varchar as SPLIT_PART(metadata$filename, '/', 2),
    report varchar as (value:report:: varchar)
    )
 LOCATION=@s3_data_report
 PATTERN = '.*json'
 AUTO_REFRESH = FALSE
 FILE_FORMAT = (TYPE = JSON)
 COMMENT = 'External table reading from s3://deel-data/data_report/';

 
 CREATE OR REPLACE MATERIALIZED VIEW RAW.API.invoice_summary_reports
 as 
 select FILE_NAME,CREATED_AT, REPORT, VALUE AS DATA
 FROM RAW.API.ext_invoice_summary_reports;