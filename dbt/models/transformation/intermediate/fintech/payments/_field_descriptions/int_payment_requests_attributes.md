# int_payment_requests_attributes

{% docs int_payment_requests_attributes__is_earned_wage_access %}
True if the payment request comes from an Earned Wage Access withdrawal
{% enddocs %}

{% docs int_payment_requests_attributes__is_debit_confirmed %}
when debit confirmations data has the payment_id then it is confirmed
{% enddocs %}

{% docs int_payment_requests_attributes__debit_confirmed_at %}
Timestamp when the debit was confirmed from debit_confirmation_data JSON
{% enddocs %}

{% docs int_payment_requests_attributes__request_last_retried_at %}
Timestamp when the request was last retried
{% enddocs %}

{% docs int_payment_requests_attributes__request_first_retried_at %}
Timestamp when the request was first retried
{% enddocs %}

{% docs int_payment_requests_attributes__is_payment_retried %}
Whether or not the payment request has been retried at least once
{% enddocs %}

{% docs int_payment_requests_attributes__number_of_retries %}
Number of payment request retries
{% enddocs %}

{% docs int_payment_requests_attributes__assignee_per_country_user_id %}
Most recent assignee user id for a given employment_country derived from assignment_rules
{% enddocs %}

{% docs int_payment_requests_attributes__treasury_id %}
ID of treasury transaction from debit_confirmation_data JSON
{% enddocs %}