# deel_hr_mass_edit_usage

{% docs deel_hr_mass_edit_usage__mass_edit_request_id %}
Primary Key
{% enddocs %}

{% docs deel_hr_mass_edit_usage__organization_id %}
Related fk to organization 
{% enddocs %}

{% docs deel_hr_mass_edit_usage__requester_profile_id %}
Profile ID of the mass edit requester
{% enddocs %}

{% docs deel_hr_mass_edit_usage__number_of_workers %}
Number of workers edited in mass edit request
{% enddocs %}

{% docs deel_hr_mass_edit_usage__created_at %}
Creation date of mass edit request
{% enddocs %}

{% docs deel_hr_mass_edit_usage__field_placement %}
Custom field placement location
{% enddocs %}

# deel_hr_errors

{% docs deel_hr_errors__hris_workflow_execution_id %}
"Unique id for each row"
{% enddocs %}

{% docs deel_hr_errors__hris_workflow_id %}
"hris workflow primary key"
{% enddocs %}

{% docs deel_hr_errors__hris_workflow_step_history_id %}
""
{% enddocs %}

{% docs deel_hr_errors__error_category %}
"the category of error - can be fixed by the user, engineering/development error or a valid error"
{% enddocs %}

{% docs deel_hr_errors__error_message %}
"The message that appeared to the user"
{% enddocs %}