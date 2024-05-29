
## fact_treasury_unreconciled_transactions

{% docs treasury_fact_treasury_unreconciled_transactions__surrogate_key %}
financial_account_id, reconciliation_id, date_time
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__financial_account_id %}
unique financial account id
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__is_reconciled %}
boolean flag demonstrated
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__tms_loaded_at %}
date transaction was created at
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__date_time %}
Reference date of the table. For this table, it will always be tms_loaded_at + 7
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__treasury_account_name %}
Name of the account
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__creator_type %}
String that identifies if the transaction was created by a admin or system
{% enddocs %}
