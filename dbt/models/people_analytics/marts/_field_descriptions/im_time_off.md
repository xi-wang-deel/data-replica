# im_time_off

{% docs im_time_off__is_recipient_reviewer %}
Boolean indicating if the worker set as reviewer is the same as the worker who is the recipient of the PTO. Due to migration issues, some information about the approvers was lost, and then the recipient was set as their own reviewer.
{% enddocs %}

{% docs im_time_off__time_off_category %}
The category of the time off. It groups the various time off types into specific categories, like Holiday or Vacation/Personal
{% enddocs %}

{% docs im_time_off__requestor_worker_id %}
The worker ID from the requestor
{% enddocs %}

{% docs im_time_off__recipient_worker_id %}
The worker ID from the recipient
{% enddocs %}

{% docs im_time_off__has_future_pto %}
Boolean indicating if worker has future approved PTO
{% enddocs %}

{% docs im_time_off__days_since_last_pto %}
How many days passed after the worker's last PTO. If the worker has started the PTO and it did not end yet, this will have value 0
{% enddocs %}

{% docs im_time_off__is_on_pto %}
Boolean indicating if the worker is on leave
{% enddocs %}

{% docs im_time_off__is_pto_request_this_week %}
Boolean indicating if there is a PTO request for the current week.
{% enddocs %}

{% docs im_time_off__is_pto_request_this_month %}
Boolean indicating if there is a PTO request for the current month.
{% enddocs %}

{% docs im_time_off__is_pto_request_this_quarter %}
Boolean indicating if there is a PTO request for the current quarter.
{% enddocs %}

{% docs im_time_off__is_pto_request_this_year %}
Boolean indicating if there is a PTO request for the current year.
{% enddocs %}

{% docs im_time_off__is_self_requested %}
Boolean indicating if the requestor and recipient are the sme.
{% enddocs %}

{% docs im_time_off__is_reviewer_manager %}
Boolean indicating if the worker reviewing the request is a manager
{% enddocs %}

{% docs im_time_off__last_updated_at %}
Last time that time_off_id has been updated.
{% enddocs %}

{% docs im_time_off__is_last_approval %}
Flag indicating if approval from the time off is the most recent one.
{% enddocs %}