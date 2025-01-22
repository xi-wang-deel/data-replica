# stg_deel_payments__payment_issues

{% docs stg_deel_payments__payment_issues__payment_issue_id %}
Primary uuid key.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__provisional_credit_in_tx_uuid %}
References the transaction.public_id from public schema. Representing provisional credit deposit into ic wallet.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__payment_id %}
References the payment (from the payments.Payments table) for which issue is belonging.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__provisional_credit_out_tx_uuid %}
References the transaction.public_id from public schema. Representing deduction of provisional credit deposit from ic wallet.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__recall_in_tx_uuid %}
References the transaction.public_id from public schema. Representing recall deposit into ic wallet.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__result %}
Result of the issue.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__recall_status %}
Recall status of the issue.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__status %}
Status of the issue.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__file_s3_key %}
Key of issue file in s3 bucket.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__notes %}
Note for the issue.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__issue_type %}
Type of the issue.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__is_eligible_for_provisional_credit %}
True if payment is eligible for provisional credit.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__created_at %}
Time of creation of the payment issue
{% enddocs %}

{% docs stg_deel_payments__payment_issues__updated_at %}
The timestamp when the row was updated.
{% enddocs %}

{% docs stg_deel_payments__payment_issues__recall_initiated_at %}
Captures date of recall initiation.
{% enddocs %}
