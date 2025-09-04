# fact_revenues_base

{% docs fact_revenues_base__is_revenue_switched %}
When a revenue record is switched to a different month due to executive request
{% enddocs %}

{% docs fact_revenues_base__status %}
Status of the revenue based on invoice
{% enddocs %}

{% docs fact_revenues_base__modification_category %}
Defining if it's regular revenue or not 
{% enddocs %}

{% docs fact_revenues_base__invoice_amount_usd %}
Total amount in USD of the invoice generating the revenue  
{% enddocs %}

{% docs fact_revenues_base__revenue_in_local_currency %}
Revenue in the original currency of the invoice  
{% enddocs %}

{% docs fact_revenues_base__is_new_contract %}
True when the contract started in the same month of this revenue record
{% enddocs %}

{% docs fact_revenues_base__is_org_active_in_revenue_month %}
True when this org generated revenue for the first time in the same month of this record 
{% enddocs %}

{% docs fact_revenues_base__previous_account_owner_id %}
ID of the previous account owner 
{% enddocs %}

{% docs fact_revenues_base__card_transaction_id %}
Identifier of a card transaction
{% enddocs %}

{% docs fact_revenues_base__mrr_in_usd %}
Sum of MRR from that given revenue record 
{% enddocs %}

{% docs fact_revenues_base__arr_in_usd %}
Sum of ARR from that given revenue record 
{% enddocs %}

{% docs fact_revenues_base__is_fake_account %}
True if the user email from this account comes from gmail, hotmail, etc
{% enddocs %} 

{% docs fact_revenues_base__pro_rata_percentage %}
Percentage of pro rate linked to that invoice
{% enddocs %}

{% docs fact_revenues_base__governing_company %}
Deel when it's a internal product and others for acquired companies 
{% enddocs %}

{% docs fact_revenues_base__primary_product_code %}
Primary product code of the given revenue. It can be eor, cor, ic, etc 
{% enddocs %}

{% docs fact_revenues_base__org_count_per_profile %}
Count of organizations linked to a given profile
{% enddocs %}

{% docs fact_revenues_base__revenue_date_ts %}
Timestamp for the revenue date based on issued date, pay date and etc. Can be null when it's deferrals once TS is N/A
{% enddocs %}



