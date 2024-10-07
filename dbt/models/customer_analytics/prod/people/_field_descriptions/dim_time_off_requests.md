{% docs dim_time_off_requests__policy_id %}
The unique identifier for the time off policy associated with this request.
{% enddocs %}

{% docs dim_time_off_requests__requestor_hris_profile_id %}
The HRIS profile ID of the employee requesting the time off.
{% enddocs %}

{% docs dim_time_off_requests__recipient_hris_profile_id %}
The HRIS profile ID of the employee for whom the time off is requested (may be different from the requestor in some cases).
{% enddocs %}

{% docs dim_time_off_requests__time_off_type %}
The type of time off being requested (e.g., vacation, sick leave, personal day).
{% enddocs %}

{% docs dim_time_off_requests__start_date %}
The start date of the requested time off period.
{% enddocs %}

{% docs dim_time_off_requests__end_date %}
The end date of the requested time off period.
{% enddocs %}

{% docs dim_time_off_requests__status %}
The current status of the time off request (e.g., pending, approved, denied).
{% enddocs %}

{% docs dim_time_off_requests__reason %}
The reason provided by the employee for requesting time off.
{% enddocs %}

{% docs dim_time_off_requests__amount %}
The amount of time off requested, typically in days or hours.
{% enddocs %}

{% docs dim_time_off_requests__requested_at %}
The timestamp when the time off request was submitted.
{% enddocs %}

{% docs dim_time_off_requests__last_approved_at %}
The maximum timestamp when the time off request was approved, if applicable.
{% enddocs %}

{% docs dim_time_off_requests__approval_details %}
JSON Object with an array for each Time Off Approval record with the ID, Status, and Approved_At timestamp, where applicable 
{% enddocs %}

