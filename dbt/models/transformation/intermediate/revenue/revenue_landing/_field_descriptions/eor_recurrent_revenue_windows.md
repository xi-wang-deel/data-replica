# eor_recurrent_revenue_windows

{% docs eor_recurrent_revenue_windows__unique_key %}
PK based on reporting date and contract id
{% enddocs %}

{% docs eor_recurrent_revenue_windows__reporting_date %}
Date when the report was made 
{% enddocs %}

{% docs eor_recurrent_revenue_windows__reporting_month %}
Month of when the report was created
{% enddocs %}

{% docs eor_recurrent_revenue_windows__reporting_month_ld %}
Last day of the reporting month
{% enddocs %}

{% docs eor_recurrent_revenue_windows__contract_id %}
Contract identifier of a given revenue
{% enddocs %}

{% docs eor_recurrent_revenue_windows__eor_contract_id %}
EOR Contract identifier of a given revenue
{% enddocs %}

{% docs eor_recurrent_revenue_windows__management_fee_usd %}
EOR Management fee of a given contract
{% enddocs %}

{% docs eor_recurrent_revenue_windows__eor_management_commission %}
Comission amount of a given contract
{% enddocs %}

{% docs eor_recurrent_revenue_windows__exclusivity_end %}
Day of when the exclusivity period ends for a given contract. We don't charge EOR during that period 
{% enddocs %}

{% docs eor_recurrent_revenue_windows__estimate_management_fee_revenue %}
Estimative EOR revenue for a given contract 
{% enddocs %}

{% docs eor_recurrent_revenue_windows__estimate_contract_count %}
Contract count
{% enddocs %}

{% docs eor_recurrent_revenue_windows__is_prior_countersigned %}
True if the contract was signed in the month before the reporting month
{% enddocs %}

{% docs eor_recurrent_revenue_windows__is_countersigned_in_month %}
True if the contract is signed in the same month of the reporting 
{% enddocs %}

{% docs eor_recurrent_revenue_windows__is_prior_created %}
True if the contract is signed before of the month of reporting 
{% enddocs %}

{% docs eor_recurrent_revenue_windows__is_created_in_month %}
True if the contract is signed in the same month of reporting 
{% enddocs %}

{% docs eor_recurrent_revenue_windows__contract_forecast_classification %}
Case when unifiying the classifications of contracts, They can be:
* prior_countersigned_in_progress
* prior_countersigned_starting_this_month
* prior_created_and_countersigned_in_month
* created_and_countersigned_in_month
{% enddocs %}
