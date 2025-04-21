# fact_requisition_activity

{% docs fact_requisition_activity__unique_key %}
Unique key based on requsition_id and date
{% enddocs %}

{% docs fact_requisition_activity__date %}
Given date
{% enddocs %}

{% docs fact_requisition_activity__is_month_last_day_or_now %}
True if given date is the last day of the month or current date
{% enddocs %}

{% docs fact_requisition_activity__count_of_candidates_on_date %}
Number of candidates active per requsition (candidates that are created but not rejected) per given date.
{% enddocs %}

{% docs fact_requisition_activity__count_of_candidates_w_active_contracts_on_date %}
Number of candidates with active contracts per requsition (candidates that have an active contract) per given date.
{% enddocs %}
