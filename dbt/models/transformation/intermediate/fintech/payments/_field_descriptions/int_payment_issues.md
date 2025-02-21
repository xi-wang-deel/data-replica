# int_payment_issues

{% docs int_payment_issues__payment_provider %}
Provider of the payment that originated the issue
{% enddocs %}

{% docs int_payment_issues__payment_country %}
Country of the payment that originated the issue
{% enddocs %}

{% docs int_payment_issues__payment_currency %}
Currency of the payment that originated the issue
{% enddocs %}

{% docs int_payment_issues__payment_amount %}
Amount in local currency of the payment that originated the issue
{% enddocs %}

{% docs int_payment_issues__payment_amount_usd %}
Amount in USD of the payment that originated the issue
{% enddocs %}

{% docs int_payment_issues__payment_status %}
Status of the payment that originated the issue
{% enddocs %}

{% docs int_payment_issues__provisional_credit_in_amount %}
Amount in local currency of the provisional credit IN transaction
{% enddocs %}

{% docs int_payment_issues__provisional_credit_in_amount_usd %}
Amount in USD of the provisional credit IN transaction
{% enddocs %}

{% docs int_payment_issues__provisional_credit_in_currency %}
Currency of the provisional credit IN transaction 
{% enddocs %}

{% docs int_payment_issues__provisional_credit_out_amount %}
Amount in local currency of the provisional credit OUT transaction
{% enddocs %}

{% docs int_payment_issues__provisional_credit_out_amount_usd %}
Amount in USD of the provisional credit OUT transaction
{% enddocs %}

{% docs int_payment_issues__provisional_credit_out_currency %}
Currency of the provisional credit OUT transaction 
{% enddocs %}

{% docs int_payment_issues__payment_created_at %}
Time of creation of the payment that originated the issue
{% enddocs %}

{% docs int_payment_issues__provisional_credit_in_created_at %}
Time of creation of the provisional credit IN transaction
{% enddocs %}

{% docs int_payment_issues__provisional_credit_out_created_at %}
Time of creation of the provisional credit OUT transaction
{% enddocs %}

{% docs int_payment_issues__balance_usd_after_provisional_credit_out %}
Contractor Balance in USD after the Provisional Credit is reverted
{% enddocs %}

{% docs int_payment_issues__next_client_payment_due_at %}
Time of the next client payment scheduled. Can be null as there are contracts that don't have recurrent scheduled payments (payg, milestones...)
{% enddocs %}

{% docs int_payment_issues__recall_created_at %}
Time of creation of the recall transaction
{% enddocs %}

{% docs int_payment_issues__recall_amount %}
Amount in local currency of the recall transaction
{% enddocs %}

{% docs int_payment_issues__recall_amount_usd %}
Amount in USD of the recall transaction
{% enddocs %}

{% docs int_payment_issues__recall_currency %}
Currency of the recall transaction 
{% enddocs %}

{% docs int_payment_issues__recall_transaction_id %}
ID of the recall transaction
{% enddocs %}

{% docs int_payment_issues__provisional_credit_in_transaction_id %}
ID of the provisional credit IN transaction
{% enddocs %}

{% docs int_payment_issues__provisional_credit_out_transaction_id %}
ID of the provisional credit OUT transaction
{% enddocs %}