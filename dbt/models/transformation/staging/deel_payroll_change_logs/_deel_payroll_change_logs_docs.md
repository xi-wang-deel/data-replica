# stg_deel_payroll_change_logs__change_log

{% docs stg_deel_payroll_change_logs_change_log__change_log_id %}
Unique identifier for each change log
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__legal_entity_id %}
Employee legal entity identifier
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__employee_contract_oid %}
Employee contract oid
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__data_point_id %}
Identifier of data point in the table
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__sync_user_id %}
User id who synced the change log
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__legal_entity_name %}
Employee legal entity name
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__employment_country_code %}
Country data
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__status %}
Status of the change log
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__is_checked_by_prm %}
Determines if PRM checked new values of such a record
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__is_important %}
Determines if we should highlight the record on the frontend
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__is_integrated_api %}
Boolean field to identify if the employee data change was done by API 
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__created_at %}
Time at which change log created
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__audit_clk_at %}
Wall clock time at which audited event's trigger call occurred
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__updated_at %}
Time at which change log updated
{% enddocs %}

{% docs stg_deel_payroll_change_logs_change_log__last_checked_at %}
Last time the change was checked by a PRM
{% enddocs %}

# stg_deel_payroll_change_logs__data_points

{% docs stg_deel_payroll_change_logs_data_points__data_point_id %}
Primary key, unique identifier for each data point
{% enddocs %}

{% docs stg_deel_payroll_change_logs_data_points__path %}
Path to the column in new/old data of audit
{% enddocs %}

{% docs stg_deel_payroll_change_logs_data_points__schema_name %}
Database schema audited table
{% enddocs %}

{% docs stg_deel_payroll_change_logs_data_points__table_name %}
Non-schema-qualified table name
{% enddocs %}

{% docs stg_deel_payroll_change_logs_data_points__data_point_name %}
Data Point name
{% enddocs %}
