# stg_deel_public__payroll_calendar_changes

{% docs stg_deel_public__payroll_calendar_changes__payroll_calendar_change_id %}
PK of the table, ID of the change
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__payroll_calendar_change_request_id %}
ID of the request
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__legal_entity_id %}
ID of the legal entity. References public.LegalEntities
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__organization_id %}
Organization ID. References public.Organizations
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__payroll_calendar_id %}
ID of the payroll calendar
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__reviewed_by_user_id %}
ID of the user that reviewed the change in the request
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__change_status %}
Status of the change or changes requested. Could be NOT_STARTED, APPROVED, REJECTED, AUTO_APPROVED or CANCELED
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__difference %}
JSON containing the old and new value from the change requested
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__version %}
Version of the change. If a client wants to make changes before a PRM has the chance to review it, the version will be version+1
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__created_at %}
Timestamp of creation
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__reviewed_at %}
Timestamp when the change was reviewed
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__updated_at %}
Timestamp when the record was updated
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_changes__reason %}
Free text for the PRM to fill with the reason for rejection or approval of the request
{% enddocs %}