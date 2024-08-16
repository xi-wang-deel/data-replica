# fact_dbt_model_executions.md

{% docs fact_dbt_model_executions__invocation_id %}
Identifier for a dbt invocation (when dbt run/dbt build is run as part of an automated transformation task)
{% enddocs %}

{% docs fact_dbt_model_executions__snowflake_query_id %}
Query ID for the longest taking query of type SELECT / CREATE TABLE AS SELECT / CREATE VIEW in Snowflake
{% enddocs %}

{% docs fact_dbt_model_executions__database %}
Target DB - TRANSFORMATION / ANALYTICS
{% enddocs %}

{% docs fact_dbt_model_executions__schema %}
Target Schema, eg deel_public
{% enddocs %}

{% docs fact_dbt_model_executions__node_id %}
Internal identifier of a model in dbt, format is like model.snowflake.fact_contracts_activity
{% enddocs %}

{% docs fact_dbt_model_executions__model %}
The name of the model in dbt, including stg, intermediate etc, all separate 
{% enddocs %}

{% docs fact_dbt_model_executions__folder %}
The direct folder where the model's .sql file lives 
{% enddocs %}

{% docs fact_dbt_model_executions__materialization %}
table / view / incremental for regular models, or snapshot / test , respectively
{% enddocs %}

{% docs fact_dbt_model_executions__tags %}
List of tags for the model in dbt, eg "hourly"
{% enddocs %}

{% docs fact_dbt_model_executions__depends_on_nodes %}
List of notes that the model depends on
{% enddocs %}

{% docs fact_dbt_model_executions__cloud_services_cost %}
The total Snowflake cloud services cost for the query, in local currency. Note that this is based on cloud credits 
used * 2.6, as the cloud services cost coming out of dbt_snowflake_monitoring appears to be vastly understated.
{% enddocs %}

{% docs fact_dbt_model_executions__compute_cost %}
Total compute cost for the query on Snowflake 
{% enddocs %}

{% docs fact_dbt_model_executions__warehouse_name %}
Warehouse name on Snowflake, typically TRANSFORMING
{% enddocs %}

{% docs fact_dbt_model_executions__warehouse_size %}
Warehouse name on Snowflake, eg X-Small / Medium
{% enddocs %}

{% docs fact_dbt_model_executions__total_run_time_seconds_dbt %}
The time the model took to run in dbt, in seconds
{% enddocs %}

{% docs fact_dbt_model_executions__total_run_time_seconds_snowflake %}
The total time the model's queries took to run on Snowflake, in seconds
{% enddocs %}

{% docs fact_dbt_model_executions__execution_time_seconds_snowflake %}
The total time the model's queries took in the execution stage, in seconds
{% enddocs %}

{% docs fact_dbt_model_executions__compilation_time_seconds_snowflake %}
The total time the model's queries took in the compile stage, in seconds
{% enddocs %}

{% docs fact_dbt_model_executions__queued_provisioning_time_seconds_snowflake %}
The total time the model's queries were queued in provisioning stage, in seconds
{% enddocs %}

{% docs fact_dbt_model_executions__queued_repair_time_seconds_snowflake %}
The total time the model's queries were queued in repair stage, in seconds
{% enddocs %}

{% docs fact_dbt_model_executions__queued_overload_time_seconds_snowflake %}
The total time the model's queries were queued in overload (eg waiting for other queries to finish to free up space on 
the cluster) stage, in seconds
{% enddocs %}

{% docs fact_dbt_model_executions__bytes_scanned %}
The number of bytes scanned to run the query on Snowflake
{% enddocs %}

{% docs fact_dbt_model_executions__bytes_written %}
The number of bytes written to run the query on Snowflake
{% enddocs %}

{% docs fact_dbt_model_executions__rows_produced %}
The number of rows returned by the query
{% enddocs %}

{% docs fact_dbt_model_executions__partitions_scanned %}
The number of partitions scanned to run the query on Snowflake
{% enddocs %}

{% docs fact_dbt_model_executions__partitions_total %}
The number of partitions used to run the query on Snowflake
{% enddocs %}

{% docs fact_dbt_model_executions__credits_used %}
The number of credits used to run the query on Snowflake
{% enddocs %}

{% docs fact_dbt_model_executions__dbt_run_started_at %}
When the dbt run started
{% enddocs %}

{% docs fact_dbt_model_executions__dbt_run_completed_at %}
When the dbt run completed
{% enddocs %}

{% docs fact_dbt_model_executions__query_started_at %}
When the query started on Snowflake
{% enddocs %}

{% docs fact_dbt_model_executions__query_completed_at %}
When the query was completed on Snowflake
{% enddocs %}

{% docs dbt_monitoring_alerts__run_date %}
The date the model that had a run-time anomaly
{% enddocs %}

{% docs dbt_monitoring_alerts__avg_execution_time_secs %}
The mean run-time of the day
{% enddocs %}

{% docs dbt_monitoring_alerts__avg_execution_time_secs_last_14d %}
Mean daily runtime for the 14 preceding days
{% enddocs %}

{% docs dbt_monitoring_alerts__stddev_execution_time_secs_last_14d %}
Standard Deviation for the preceding 14 days
{% enddocs %}

{% docs dbt_monitoring_alerts__daily_diff_secs %}
The difference between runtime on the day vs the previous 14
{% enddocs %}

{% docs dbt_monitoring_alerts__daily_diff_stddevs %}
The difference between runtime on the day vs the previous 14
{% enddocs %}
