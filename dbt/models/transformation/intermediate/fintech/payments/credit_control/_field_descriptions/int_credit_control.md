# int_credit_control

{% docs int_credit_control__admin_org_link %}
Link to the Org profile in Deel Admin.
{% enddocs %}

{% docs int_credit_control__csm %}
The name of csm.
{% enddocs %}

{% docs int_credit_control__current_overdue_days_cnt %}
The current number of days in overdue status.
{% enddocs %}

{% docs int_credit_control__overdue_days_cnt %}
The current number of days in overdue status.
{% enddocs %}

{% docs int_credit_control__is_current_state %}
If True — it shows currently overdue invoices.
{% enddocs %}

{% docs int_credit_control__paid_or_current_date %}
For currently paid invoices shows paid date, for currently overdue — current date.
{% enddocs %}

{% docs int_credit_control__modified_due_date %}
Modified child invoice due date which takes into account NetX payment terms.
{% enddocs %}

{% docs int_credit_control__invoice_category %}
Custom invoice category based on invoice type. This field mimics logic outlined in the admin credit control dashboard.
{% enddocs %}

{% docs int_credit_control__product_category %}
Custom product category based on contract type or invoice type. This field mimics logic outlined in the admin credit control dashboard.
{% enddocs %}

{% docs int_credit_control__collection_stages %}
Collection process is divided into steps and the onboarding step, in each step we escalate the collection step until the point we can stop giving service to the customer.
{% enddocs %}

{% docs int_credit_control__collection_actions %}
The list of actions team should perform based on overdue days.
{% enddocs %}

{% docs int_credit_control__invoice_id %}
The id of an invoice.
{% enddocs %}

{% docs int_credit_control__overdue_days_bucket %}
Buckets based on day diff between paid date/current date and due date.
{% enddocs %}

