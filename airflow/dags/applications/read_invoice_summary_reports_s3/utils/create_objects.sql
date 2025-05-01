create schema if not exists {db}.{schema};
create table if not exists {db}.{schema}.{table_name}(
	FILE_NAME VARCHAR,
	CREATED_AT TIMESTAMP_NTZ,
	DATA VARIANT
)
COMMENT = 'Invoice Summary Report from S3 s3://deel-data/data_report/';
