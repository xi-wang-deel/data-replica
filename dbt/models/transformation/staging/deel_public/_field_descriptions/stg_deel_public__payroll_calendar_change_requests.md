# stg_deel_public__payroll_calendar_change_requests

{% docs stg_deel_public__payroll_calendar_change_requests__payroll_calendar_change_request_id %}
PK of the table. ID of the request
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__legal_entity_id %}
ID of the legal entity. References public.LegalEntities
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__organization_id %}
Organization ID. References public.Organizations
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__payroll_settings_id %}
ID of the payroll settings or payroll group. References employment.payroll_settings
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__requested_by_user_id %}
ID of the user that requested the change, could be internal or client. References public.Users
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__is_super_user %}
Boolean that indicates if it's a super user. Therefore doesn't need approval on the request
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__request_review_status %}
Status of the request. This could be NOT_STARTED, IN_PROGRESS, COMPLETED, or CANCELED
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__tax_year %}
Tax year
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__version %}
Stores the current version for the change request. It defaults to 1.
If a client wants to make changes before a PRM has the chance to review it, the version will be version+1
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__created_at %}
Timestamp of the creation
{% enddocs %}

{% docs stg_deel_public__payroll_calendar_change_requests__updated_at %}
Timestamp of the record update
{% enddocs %}