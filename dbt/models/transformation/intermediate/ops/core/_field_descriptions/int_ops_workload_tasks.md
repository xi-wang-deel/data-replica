# int_ops_workload_tasks

{% docs int_ops_workload_tasks__unique_key %}
Unique idenfier for the model
{% enddocs %}

{% docs int_ops_workload_tasks__task_id %}
Unique idenfier for the task, relevant to the task type
{% enddocs %}

{% docs int_ops_workload_tasks__time_to_complete_calendar_seconds %}
Time taken for the task to be completed in calendar seconds. 
This is the raw time between the created_at and completed_at timestamp. Null if the task is not yet completed.
{% enddocs %}

{% docs int_ops_workload_tasks__resolution_time_calendar_seconds %}
Time taken for the task to be resolved in calendar seconds. 
This is not necessarily the raw time between created and completed as the resolution time may pause or start later after the task is created. 
Null if the task is not yet completed.
Including weekends.
{% enddocs %}

{% docs int_ops_workload_tasks__process_time_calendar_seconds %}
Time taken for the task to be processed in calendar seconds. This is the time spent working on the task.
This is not necessarily the raw time between created and completed as the processing time may pause or start later after the task is created. 
Null if the task is not yet completed.
Including weekends.
{% enddocs %}

{% docs int_ops_workload_tasks__resolution_time_business_seconds %}
Time taken for the task to be resolved in calendar seconds. 
This is not necessarily the raw time between created and completed as the resolution time may pause or start later after the task is created. 
Null if the task is not yet completed.
Excluding weekends.
{% enddocs %}

{% docs int_ops_workload_tasks__process_time_business_seconds %}
Time taken for the task to be processed in calendar seconds. This is the time spent working on the task.
This is not necessarily the raw time between created and completed as the processing time may pause or start later after the task is created. 
Null if the task is not yet completed.
Excluding weekends.
{% enddocs %}

{% docs int_ops_workload_tasks__resolution_time_sla_target_seconds %}
Number of target seconds for the resolution time SLA.
{% enddocs %}

{% docs int_ops_workload_tasks__processing_time_sla_target_seconds %}
Number of target seconds for the processing time SLA.
{% enddocs %}

{% docs int_ops_workload_tasks__resolution_time_sla_name %}
Name of the resolution time SLA.
{% enddocs %}

{% docs int_ops_workload_tasks__processing_time_sla_name %}
Name of the processing time SLA.
{% enddocs %}

{% docs int_ops_workload_tasks__is_resolution_time_sla_target_in_business_hours %}
Boolean to indicate if the resolution time SLA is measured in business hours. False if measured in calendar hours.
{% enddocs %}

{% docs int_ops_workload_tasks__is_processing_time_sla_target_in_business_hours %}
Boolean to indicate if the processing time SLA is measured in business hours. False if measured in calendar hours.
{% enddocs %}

{% docs int_ops_workload_tasks__is_resolution_time_sla_breached %}
Boolean to indicate if the resolution time SLA was breached.
{% enddocs %}

{% docs int_ops_workload_tasks__is_processing_time_sla_breached %}
Boolean to indicate if the processing time SLA was breached.
{% enddocs %}

{% docs int_ops_workload_tasks__task_id_type %}
Type of ID that the task id refers to eg ticket_id, contract_id
{% enddocs %}

{% docs int_ops_workload_tasks__task_subtype %}
Subtype of the task, specific to each task type
{% enddocs %}

{% docs int_ops_workload_tasks__task_type %}
Type of the task, specific to each tool
{% enddocs %}

{% docs int_ops_workload_tasks__team %}
The team that carries out the task
{% enddocs %}

{% docs int_ops_workload_tasks__operational_unit %}
The Operational Unit linked to the task. This is normally the same as team, however it can differ for GSC.
{% enddocs %}

{% docs int_ops_workload_tasks__tool %}
The tool where the task is sourced from; jira, zendesk, workbench or admin
{% enddocs %}

{% docs int_ops_workload_tasks__completed_at %}
Timestamp when the task was completed
{% enddocs %}

{% docs int_ops_workload_tasks__started_at %}
Timestamp when the task was started
{% enddocs %}

{% docs int_ops_workload_tasks__tool_assignee_id %}
Unique ID of the current assignee of the task, in the format of the tool's user ID. eg for zendesk tasks this is the user_id in ZD
{% enddocs %}

{% docs int_ops_workload_tasks__deel_user_assignee_id %}
Unique Deel user ID of the current assignee of the task
{% enddocs %}

{% docs int_ops_workload_tasks__tool_status %}
Status of the task, specific to the tool. Eg for Zendesk ticket, the ticket status
{% enddocs %}

{% docs int_ops_workload_tasks__country_code %}
Two letter code of the country that the task is carried out for
{% enddocs %}

{% docs int_ops_workload_tasks__is_on_time_completion_sla_breached %}
Boolean to indicate if the on time completion SLA is breached. This compares the completed at time to the sla target.
{% enddocs %}

{% docs int_ops_workload_tasks__assignee_email %}
Work email address of the latest assignee of the task
{% enddocs %}

{% docs int_ops_workload_tasks__sla_target_at %}
Timestamp when the task is expected to be completed
{% enddocs %}

{% docs int_ops_workload_tasks__was_ai_involved %}
Boolean to indicate if AI inputted into this task completion but did not fully solve it. This may be that it carried out a first approval, but a manual approval was also needed.
{% enddocs %}

{% docs int_ops_workload_tasks__was_fully_ai_handled %}
Boolean to indicate if AI fully handled this task and no human was needed.
{% enddocs %}
