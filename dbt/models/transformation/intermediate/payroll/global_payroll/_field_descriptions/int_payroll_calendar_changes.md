# int_payroll_calendar_changes

{% docs int_payroll_calendar_changes__legal_entity_id %}
ID of the legal entity. References public.LegalEntities
{% enddocs %}

{% docs int_payroll_calendar_changes__organization_id %}
Organization ID. References public.Organizations
{% enddocs %}

{% docs int_payroll_calendar_changes__payroll_calendar_change_id %}
ID of the change
{% enddocs %}

{% docs int_payroll_calendar_changes__payroll_calendar_change_request_id %}
ID of the request
{% enddocs %}

{% docs int_payroll_calendar_changes__payroll_calendar_id %}
ID of the payroll calendar
{% enddocs %}

{% docs int_payroll_calendar_changes__reviewed_by_user_id %}
ID of the user that reviewed the change in the request
{% enddocs %}

{% docs int_payroll_calendar_changes__change_status %}
Status of the change or changes requested. Could be NOT_STARTED, APPROVED, REJECTED, AUTO_APPROVED or CANCELED
{% enddocs %}

{% docs int_payroll_calendar_changes__changed_field %}
Date requested to change. E.g.: Pay date, submission date
{% enddocs %}

{% docs int_payroll_calendar_changes__new_value %}
New date requested
{% enddocs %}

{% docs int_payroll_calendar_changes__old_value %}
Old date, the one that eas requested for change
{% enddocs %}

{% docs int_payroll_calendar_changes__unique_key %}
PK of the table, composed by payroll_calendar_change_id and the date changed (changed_field)
{% enddocs %}

{% docs int_payroll_calendar_changes__version %}
Version of the change. If a client wants to make changes before a PRM has the chance to review it, the version will be version+1
{% enddocs %}

{% docs int_payroll_calendar_changes__created_at %}
Timestamp of creation
{% enddocs %}

{% docs int_payroll_calendar_changes__reviewed_at %}
Timestamp when the change was reviewed
{% enddocs %}

{% docs int_payroll_calendar_changes__updated_at %}
Timestamp when the record was updated
{% enddocs %}

{% docs int_payroll_calendar_changes__is_latest_version %}
Flag indicating if it's the latest version of the change
{% enddocs %}
