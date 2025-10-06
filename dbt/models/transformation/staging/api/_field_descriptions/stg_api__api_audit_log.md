# stg_api__api_audit_log

{% docs stg_api__api_audit_log__unique_key %}
A surrogate unique key for each API ingestion
{% enddocs %}
{% docs stg_api__api_audit_log__dag_id %}
ID for the DAG that ran the job to ingest data from the API
{% enddocs %}

{% docs stg_api__api_audit_log__task_id %}
ID for the airflow task ran the job to ingest data from the API
{% enddocs %}

{% docs stg_api__api_audit_log__url %}
The API endpoint full url
{% enddocs %}

{% docs stg_api__api_audit_log__payload %}
payload data for the request
{% enddocs %}

{% docs stg_api__api_audit_log__parameters %}
Request parameters
{% enddocs %}

{% docs stg_api__api_audit_log__request_method %}
Request method
{% enddocs %}

{% docs stg_api__api_audit_log__error_message %}
Response error message
{% enddocs %}

{% docs stg_api__api_audit_log__operator %}
The hook used to set up the API ingestion
{% enddocs %}

{% docs stg_api__api_audit_log__status_code %}
Response status code
{% enddocs %}

{% docs stg_api__api_audit_log__rows_retrieved %}
Number of rows retried by the ingestion
{% enddocs %}

{% docs stg_api__api_audit_log__created_at %}
Timestamp for the API ingestion
{% enddocs %}

{% docs stg_api__api_audit_log__request_started_at %}
Request start timestamp
{% enddocs %}

{% docs stg_api__api_audit_log__request_ended_at %}
Request end timestamp
{% enddocs %}
