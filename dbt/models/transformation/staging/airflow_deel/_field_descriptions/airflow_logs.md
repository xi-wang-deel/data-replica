# airflow_logs

{% docs airflow_logs__task_key %}
A unique hash key based on the following fields 'task_id', 'dag_id' and 'execution_date'.
{% enddocs %}

{% docs airflow_logs__task_key_new %}
A unique hash key based on the following fields 'task_id', 'dag_id', 'run_id' and 'map_index'.
{% enddocs %}

{% docs airflow_logs__task_id %}
The Airflow task instance id, same value as shown in the Airflow UI.
{% enddocs %}

{% docs airflow_logs__dag_id %}
The Airflow dag name, same value as shown in the Airflow UI.
{% enddocs %}

{% docs airflow_logs__dbt_invocation_id %}
The DBT invocation id associated to the task instance, this value represents
the dbt execuition for this exact Airflow task instance.
{% enddocs %}

{% docs airflow_logs__state %}
The Airflow task execution state, e.g. SUCCESS, FAILED.
{% enddocs %}

{% docs airflow_logs__run_type %}
The Airflow task execution type refers to the execution trigger, where we can have values like
manual for manual or api triggered executions and scheduled for cron based executions.
{% enddocs %}

{% docs airflow_logs__execution_date %}
The Airflow DAG logical execution date.
{% enddocs %}

{% docs airflow_logs__dag_start_date %}
The Airflow DAG real starting timestamp.
{% enddocs %}

{% docs airflow_logs__dag_end_date %}
The Airflow DAG real ending timestamp.
{% enddocs %}

{% docs airflow_logs__run_id %}
The Airflow run id as shown in the UI, composed by "run_type"_"execution_date".
{% enddocs %}

{% docs airflow_logs__map_index %}

{% enddocs %}

{% docs airflow_logs__task_start_date %}
Airflow Task real starting date as shown in the Airflow UI.
{% enddocs %}

{% docs airflow_logs__task_end_date %}
Airflow Task real ending date as shown in the Airflow UI.
{% enddocs %}

{% docs airflow_logs__duration %}
The Airflow task duration in seconds.
{% enddocs %}

{% docs airflow_logs__try_number %}
The Airflow task instance try round, where 1 represents the first execution and higher values
represents retries.
{% enddocs %}

{% docs airflow_logs__max_tries %}
The max number of retries configured to the Airflow task or DAG if the task level config is not specified.
{% enddocs %}

{% docs airflow_logs__operator %}
The type of Airflow operator used to execute the task.
{% enddocs %}
