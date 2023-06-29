# stg_deel_treasury__financial_account_balances_transaction_diffs

{% docs deel_treasury__financial_account_balances_transaction_diffs__id %}
financial account transaction balance difference unique identifier 
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__financial_account_id %}
financial account unique id
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__transactions_sum %}
transaction sum
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__balance_diff %}
transaction difference
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__calculation_day %}
date that record was calculated
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__created_at %}
date record was created
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__fivetran_deleted %}
fivetran deleted timestamp
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__fivetran_synced %}
fivetran synced timestamp
{% enddocs %}

# stg_deel_treasury_date_balances

{% docs deel_treasury__deel_treasury_date_balances__balance_id %}
id
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__creator_user_id %}
added by
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__creator_type %}
added by type
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__financial_account_key %}
surrogate key made up of provider, name and currency, else financial account id
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__provider %}
provider name
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__name %}
account name
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__currency %}
denomination of balance
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__balance %}
balance of financial account on given date in denominated currency
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__balance_usd %}
balance of financial account on given date in USD
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__created_at %}
timestamp at which recorded was created
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__deleted_at %}
casting of null as a timestamp 
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__balance_date %}
date in which balance record occurred. Not to be confused for when record was created as a data point
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances___fivetran_deleted %}
boolean value for value deleted from fivetran deleting record
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances___fivetran_synced %}
timestamp for fivetran syncing data
{% enddocs %}