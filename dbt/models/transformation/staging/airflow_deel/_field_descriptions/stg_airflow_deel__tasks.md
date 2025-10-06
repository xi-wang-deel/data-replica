# stg_airflow_deel__tasks

{% docs stg_airflow_deel__tasks__dag_key %}
A unique hash key composed by the following fields 'dag_id_cleaned' and 'execution_date'.
{% enddocs %}

{% docs stg_airflow_deel__tasks__run_key %}
A unique hash key composed by the following fields 'run_id' and 'dag_id'.
{% enddocs %}

{% docs stg_airflow_deel__tasks__run_time_mins %}
The Airflow task runtime in minutes.
{% enddocs %}

{% docs stg_airflow_deel__tasks__is_run_failed %}
True if the sate column is different then success.
{% enddocs %}

{% docs stg_airflow_deel__tasks__is_run_success %}
True if the sate column is is equals to success.
{% enddocs %}
