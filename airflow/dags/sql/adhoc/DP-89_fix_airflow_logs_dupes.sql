alter table transformation.dbt_internal_metrics.airflow_logs add RUN_ID	VARCHAR(16777216);
alter table transformation.dbt_internal_metrics.airflow_logs add MAP_INDEX	NUMBER(38,0);
alter table transformation.dbt_internal_metrics.airflow_logs add TASK_START_DATE	TIMESTAMP_NTZ(9);
alter table transformation.dbt_internal_metrics.airflow_logs add TASK_END_DATE	TIMESTAMP_NTZ(9);
alter table transformation.dbt_internal_metrics.airflow_logs add DURATION	FLOAT;
alter table transformation.dbt_internal_metrics.airflow_logs add TRY_NUMBER	NUMBER(38,0);
alter table transformation.dbt_internal_metrics.airflow_logs add MAX_TRIES	NUMBER(38,0);
alter table transformation.dbt_internal_metrics.airflow_logs add OPERATOR	VARCHAR(16777216);
alter table transformation.dbt_internal_metrics.airflow_logs add TASK_KEY_NEW VARCHAR(32);

update transformation.dbt_internal_metrics.airflow_logs 
set map_index = -1 
where map_index is null;
