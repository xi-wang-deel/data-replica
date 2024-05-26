
## fact_treasury_missing_balances

{% docs treasury_fact_treasury_missing_balances__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_id %}
Unique treasury balance identifier for each balance record
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_creation_status %}
describes when balance was added relative to the actual date of occurrence
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_creation_status_agg %}
string which captures health of balances added one day after they occur
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__currency %}
denomination of balance
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__usd_balance %}
financial balance in USD
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__has_missing_balance %}
boolean flag which indicates if a financial account balance is missing for a given day
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__has_system_creator_type %}
boolean flag which indicates if a financial account had a creator_type = 'System'
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_at %}
Balance at date. It will autocomplete for missing balances
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_created_at %}
Date the balance was created.
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__first_system_creator_type_at %}
First date the financial_account_id had a creator_type = 'System'
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__creator_type %}
String that identifies if the transaction was created by a admin or system
{% enddocs %}
