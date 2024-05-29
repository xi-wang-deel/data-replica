## deel_pto_employee_status.sql

{% docs deel_pto_employee_status__first_past_pto_date %}
Returns the date of the most recent PTO exercised.
{% enddocs %}

{% docs deel_pto_employee_status__first_future_pto_date %}
Returns the date of the next closest PTO planned.
{% enddocs %}

{% docs deel_pto_employee_status__has_pto_in_next_5_days %}
Returns TRUE is a user has PTO scheduled in the following 5 days.
{% enddocs %}

{% docs deel_pto_employee_status__was_on_pto_in_past_2_days %}
Returns TRUE is a user had PTO scheduled in the past 2 days.
{% enddocs %}

{% docs deel_pto_employee_status__is_on_pto_now %}
Returns TRUE if a user is currently out of office.
{% enddocs %}
