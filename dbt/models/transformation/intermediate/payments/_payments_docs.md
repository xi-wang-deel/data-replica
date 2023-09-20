{% docs fact_payments__first_succeeded_at %}
Timestamp for the first withdrawal notification with SUCCEEDED status corresponding to the payment ID.

For a period of time, there was no withdrawal notification for JPMorgan and Coinbase payments, in those cases the updated_at was used from the payments table.

This should have been fixed on 2023-03-09.
{% enddocs %}

{% docs fact_payments__first_failed_at %}
Timestamp for the first withdrawal notification with FAILED status corresponding to the payment ID.

For a period of time, there was no withdrawal notification for JPMorgan and Coinbase payments, in those cases the updated_at was used from the payments table.

This should have been fixed on 2023-03-09.
{% enddocs %}

# int_payments_method

{% docs int_payments_method__profile_id %}
Id of profile to join on dim_profile model
{% enddocs %}


