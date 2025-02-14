# dim_time_off_requests_source

{% docs dim_time_off_requests_source__policy_id %}
The unique identifier for the time off policy associated with this request.
{% enddocs %}

{% docs dim_time_off_requests_source__requestor_deel_people_id %}
The HRIS profile ID of the employee requesting the time off.
{% enddocs %}

{% docs dim_time_off_requests_source__recipient_deel_people_id %}
The HRIS profile ID of the employee for whom the time off is requested (may be different from the requestor in some cases).
NULL for EOR employees.
{% enddocs %}

{% docs dim_time_off_requests_source__organization_uuid %}
Alphanumeric identifier for the organization
{% enddocs %}

{% docs dim_time_off_requests_source__time_off_type %}
The type of time off being requested (e.g., vacation, sick leave, personal day).
{% enddocs %}

{% docs dim_time_off_requests_source__start_date %}
The start date of the requested time off period.
{% enddocs %}

{% docs dim_time_off_requests_source__end_date %}
The end date of the requested time off period.
{% enddocs %}

{% docs dim_time_off_requests_source__status %}
The current status of the time off request (e.g., pending, approved, denied).
NULL for EOR employees.
{% enddocs %}

{% docs dim_time_off_requests_source__reason %}
The reason provided by the employee for requesting time off.
{% enddocs %}

{% docs dim_time_off_requests_source__amount %}
The amount of time off requested, typically in days or hours.
{% enddocs %}

{% docs dim_time_off_requests_source__requested_at %}
The timestamp when the time off request was submitted.
NULL for EOR employees.
{% enddocs %}

{% docs dim_time_off_requests_source__last_approved_at %}
The maximum timestamp when the time off request was approved, if applicable.
NULL for EOR employees.
{% enddocs %}

{% docs dim_time_off_requests_source__approval_details %}
JSON Object with an array for each Time Off Approval record with the ID, Status, and Approved_At timestamp, where applicable.
NULL for EOR employees.
{% enddocs %}

{% docs dim_time_off_requests_source__policy_name %}
Type of Time Off Policy related to this Time Off request
{% enddocs %}

{% docs dim_time_off_requests_source__entitlement_unit %}
The unit that the amount of Time off is denominated in. For example Business Day, Hour, Minute, etc. 
{% enddocs %}

{% docs dim_time_off_requests_source__balance_tracking_type %}
The way that the time off balance is tracked by the Employer. For example, inflexible, flexible - no limit, flexible_up_to_yearly_allowance, etc
{% enddocs %}

{% docs dim_time_off_requests_source__tracking_cadence %}
The cadence that a unit of time off is tracked. For example, a fixed day.
{% enddocs %}

{% docs dim_time_off_requests_source__tracking_unit %}
The tracking unit for time off. Typically, the value is null or a YEAR.
{% enddocs %}
