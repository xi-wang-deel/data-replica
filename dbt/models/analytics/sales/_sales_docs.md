

{% docs date %}
The month for each row of facts.
{% enddocs %}

{% docs organization_id_sales %}
The organization identifier, which the facts are related to. 
{% enddocs %}

{% docs total_contracts_w_work_visa_active %}
Count of all contracts where has_work_visa = true 
{% enddocs %}

{% docs total_contracts_w_mob_mgmt_fee_subscription_active %}
Count of all contracts where has_mobility_management_fee_subscription = true 
{% enddocs %}

{% docs eor_contracts_w_work_visa_active %}
Count of active EOR contracts where has_work_visa = true 
{% enddocs %}

{% docs eor_contracts_w_mob_mgmt_fee_subscription_active %}
Count of active EOR contracts where has_mobility_management_fee_subscription = true 
{% enddocs %}







{% docs sales_product_signals__unique_key %}
Surrogate key created with organization, signal id, and timestamp of creation.
{% enddocs %}

{% docs sales_product_signals__signal_id %}
ID of the product signal.
{% enddocs %}

{% docs sales_product_signals__signal_name %}
Name of the product signal.
{% enddocs %}

{% docs sales_product_signals__referral_name %}
Combination of Organization Name, Signal Name, and Created Quarter. Only utilize the first 30 characters for Organization Name and Signal Name - this adheres to the 80 character max. 
{% enddocs %}

{% docs sales_product_signals__unit_ct %}
Count of the units that meet the signal. This can be anything depending on the nature of the signal. E.g. if the signal is "IC contract active > 1 year", this will return the # of IC contracts that have been active for > 1 year for a given organization. If the signal is "Org has expanded last 6 months", this will return the # of countries that the organization has expanded to with an IC contract in the last 6 months.
{% enddocs %}

{% docs sales_product_signals__unit_details %}
List of the units that meet the signal. This can be anything depending on the nature of the signal. E.g. if the signal is "IC contract active > 1 year", this will return the list of IC contracts that have been active for > 1 year for a given organization. If the signal is "Org has expanded last 6 months", this will return the list of countries that the organization has expanded to with an IC contract in the last 6 months.
{% enddocs %}

{% docs sales_product_signals__recommended_product %}
Product that should be recommended by the account owner.
{% enddocs %}

{% docs sales_product_signals__created_quarter %}
The Quarter and Year that the signal was created - 'QQ YYYY' format.
{% enddocs %}

{% docs sales_product_signals__created_at %}
Timestamp that the signal was generated. This will align with when the model is run.
{% enddocs %}

{% docs sales_product_signals__updated_at %}
This matched the created_at field. We use updated_at as part of the Syncari configuration to only import updated records. 
{% enddocs %}
