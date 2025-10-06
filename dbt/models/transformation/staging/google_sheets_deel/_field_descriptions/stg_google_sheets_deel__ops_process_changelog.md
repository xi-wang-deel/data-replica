# stg_google_sheets_deel__ops_process_changelog

{% docs stg_google_sheets_deel__ops_process_changelog__granular_process_id %}
If it is a sub process, this is the subprocess ID, otherwise the process ID
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__parent_process_id %}
Parent Process ID (overall workflow that includes this process)
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__process_id %}
ID of the process9may be duplicated if there are sub processes)
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__sub_process_id %}
ID of the sub process, null if the granularity is process level
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__effective_from %}
Timestamp when this row is effective from. For any rows that have always been effective, this is set to 1970-01-01.
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__effective_to %}
Timestamp when this row is effective to. For any rows that are always effective (ie not yet deactivated), this is set to 9099-12-31.
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__formatted_sla_name %}
In the format team - process_name - TPT plus any custom name entered in the sheet. Null if there is no SLA target set in the sheet.
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__granularity %}
process or sub_process. This tells us which level the row is on.
If it is a process then the field values apply to all sub tasks in the process. However if it is 'sub_process' then they only apply to subtasks of this particular type.
This allows us to have different SLAs set for different subtypes
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__is_sla_in_business_hours %}
Boolean to indicate if the Admin SLA is in business hours
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__is_workbench_assignee_required %}
Workbench configuration; boolean to indicate if a WB assignee is required to make tasks in this process valid.
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__jira_tpt_sla %}
Jira configuration; name of the Jira SLA that we want to apply to the TPT of this process
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__jira_trt_sla %}
Jira configuration; name of the Jira SLA that we want to apply to the TRT of this process
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__operational_unit %}
The Operational Unit linked to the task. This is normally the same as team, however it can differ for GSC.
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__owner_name %}
Name of the ops team member owning this process
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__process_changelog_order %}
Ascending count of process level activity. ie if there have been changes to the process, this will be more than 1
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__process_join_key %}

{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__process_key %}
Name of the process with the spaces and capital letters removed.
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__process_name %}
Name of the process
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__sla_name %}
Admin SLA configuration; Custom name to append to the standard sla name to identify it (eg the quarter it references)
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__sla_target_seconds %}
Admin SLA configuration; Number of seconds for the TPT target
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__sla_value_target %}
Numeric value for the SLA target. In the units specified in SLA units columns
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__sla_value_unit %}
Units that the SLA target is specified in; seconds, minutes, hours or days.
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__sub_process_key %}
Name of the sub process with the spaces and capital letters removed
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__sub_process_name %}
Name of the sub process
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__team %}
Team owning the process
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__tool %}
Tool that the process is carried out on; Admin, Workbench, Zendesk, Jira, Slack or PRM Portal
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__unique_key %}
Unique key of the model; process_id, sub_process_id, activated_at
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__workbench_comparison_type %}
Workbench configuration; Type of comparison between the task type and the value; equals, contains or list
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__workbench_task_filter %}
Workbench configuration; Name of the task type in WB
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__workbench_team %}
Workbench configuration; WB team that carries out the task
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__row_inserted_at %}
Timestamp when this row in the sheet was inserted
{% enddocs %}

{% docs stg_google_sheets_deel__ops_process_changelog__main_sla_metric %}
This is the SLA that is mainly used to assess this task's performance. A lot of tasks have multiple SLAs and this indicates which is considered 'main'
{% enddocs %}

