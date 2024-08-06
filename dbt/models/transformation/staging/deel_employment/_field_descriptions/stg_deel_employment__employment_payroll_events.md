# stg_deel_employment__employment_payroll_events

{% docs stg_deel_employment__employment_payroll_events__employment_id %}
Table PK
{% enddocs %}

{% docs stg_deel_employment__employment_payroll_events__employment_payroll_event_id %}
Reference to employment payroll event table 
{% enddocs %}

{% docs stg_deel_employment__employment_payroll_events__payroll_event_id %}
Reference to payroll event table
{% enddocs %}

{% docs stg_deel_employment__employment_payroll_events__created_by %}
Name of profile that created the employment payroll event
{% enddocs %}

{% docs stg_deel_employment__employment_payroll_events__employee_status %}
Status of employment in the payroll event. It could be:
1. active: this status indicates that the employee is currently employed and actively working for the company. All payroll calculations, benefits, and other employment-related activities are applicable to them
2. leaver: This status is assigned to employees who are in the process of leaving the company. It indicates that the employee has an end date and will not be included in future payroll cycles after their termination date.
3. terminated: This status signifies that the employment relationship has been officially ended. The employee's profile is deactivated, and they will no longer appear in the active staff list. However, their details remain in the system for record-keeping purposes.
4. on_leave: This status is used for employees who are temporarily not working due to various types of leave such as maternity leave, sick leave, or any other approved leave. They are still considered employees but are not actively working during the leave period.
5. amended: This status indicates that there has been a change or correction in the employee's details or payroll information. This could include changes in salary, job title, or other employment conditions that need to be updated in the payroll system.
6. starter: This status is used for new employees who have recently joined the company. It indicates that the employee was not present in the previous payroll cycle but is now included in the current cycle
{% enddocs %}

{% docs stg_deel_employment__employment_payroll_events__created_at %}
Date when the employment payroll event record was created
{% enddocs %}

{% docs stg_deel_employment__employment_payroll_events__updated_at %}
last date when the employment payroll event record was updated
{% enddocs %}

{% docs stg_deel_employment__employment_payroll_events___fivetran_synced %}
""
{% enddocs %}
