# int_deel_advances_repaid_by_failed_invoices

{% docs int_deel_advances_repaid_by_failed_invoices__advance_id %}
Primary key. References public.advances.id
{% enddocs %}

{% docs int_deel_advances_repaid_by_failed_invoices__profile_id %}
Contractor profile ID. References public.profile.id
{% enddocs %}

{% docs int_deel_advances_repaid_by_failed_invoices__failed_invoice_ids %}
List of IDs of the failed transactions that were supposed to settle (at least partly) the advance
{% enddocs %}

{% docs int_deel_advances_repaid_by_failed_invoices__failed_transaction_ids %}
List of IDs of the failed invoices that were supposed to settle (at least partly) the advance
{% enddocs %}


# int_deel_advances

{% docs int_deel_advances__approval_type %}
Approval type: auto_approved or manual_approval
{% enddocs %}

{% docs int_deel_advances__advance_amount_bucket %}
Advance amount bucket category
{% enddocs %}

{% docs int_deel_advances__out_of_limit_bucket %}
Out of limit pct bucket category
{% enddocs %}

{% docs int_deel_advances__created_date_category %}
Advance created timestamp category. 30+ days or the created date.
{% enddocs %}

{% docs int_deel_advances__custom_status %}
Advance status, using custom logic
{% enddocs %}

{% docs int_deel_advances__out_of_limit_pct %}
Advance_amount divided by limit_amount
{% enddocs %}

{% docs int_deel_advances__days_until_due %}
Number of days until due date
{% enddocs %}

{% docs int_deel_advances__approved_advance_index %}
Time index for advances ordered by approved at timestamp per profile_id
{% enddocs %}

{% docs int_deel_advances__paid_advance_index %}
The index for paid advances ordered by approved at timestamp per profile_id
{% enddocs %}

{% docs int_deel_advances__days_to_repay_against_due_date %}
Number of days between due date and settled_at
{% enddocs %}

{% docs int_deel_advances__days_to_repay_against_withdrawn_date %}
Number of days between due date and first withdrawal transaction date of advance
{% enddocs %}

{% docs int_deel_advances__repayment_amount %}
Total repayment amount via transactions
{% enddocs %}

{% docs int_deel_advances__repayments_count %}
Number of repayments via transactions
{% enddocs %}

{% docs int_deel_advances__external_repayment_amount %}
Total external repayment amount via repayments table
{% enddocs %}

{% docs int_deel_advances__external_repayments_count %}
Number of external repayments via repayments table
{% enddocs %}

{% docs int_deel_advances__internal_repayment_amount %}
Total internal repayment amount via repayments table
{% enddocs %}

{% docs int_deel_advances__internal_repayments_count %}
Number of internal repayments via repayments table
{% enddocs %}

{% docs int_deel_advances__is_overdue_for_over_2_days %}
Whether or not the advance is overdue for greater than the grace period
{% enddocs %}

{% docs int_deel_advances__has_been_overdue %}
Whether or not the advance has ever been overdue
{% enddocs %}

{% docs int_deel_advances__has_been_paid %}
Whether or not the advance has been paid
{% enddocs %}

{% docs int_deel_advances__is_paid_within_grace_period %}
Whether or not the advance was paid within the grace period
{% enddocs %}

{% docs int_deel_advances__is_within_grace_period %}
Whether or not the advance is currently within the grace period
{% enddocs %}

{% docs int_deel_advances__is_new_advance_user %}
Whether or not the advance is the first approved advance per profile_id
i.e. approved_advance_index = 1
{% enddocs %}

{% docs int_deel_advances__is_new_paying_advance_user %}
Whether or not the advance is the first approved paid advance per profile_id
i.e. paid_advance_index = 1
{% enddocs %}

{% docs int_deel_advances__is_repaid_with_failed_invoice %}
Whether or not the advance has been repaid with at least one failed invoice
{% enddocs %}

{% docs int_deel_advances__settled_or_current_date %}
First settled at date, if it exists, or the current date
{% enddocs %}

{% docs int_deel_advances__first_overdue_at %}
Timestamp when the advance was first overdue
{% enddocs %}

{% docs int_deel_advances__first_settled_at %}
Timestamp when the advance was first settled
{% enddocs %}

{% docs int_deel_advances__withdrawn_at %}
Timestamp when the first pay-in withdrawal transaction for the advance was created
{% enddocs %}
