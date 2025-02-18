# int_sales_crediting_partners_arr

{% docs int_sales_crediting_partners_arr__uid %}
UID created from the comp arr uid and the pro id 
{% enddocs %}

{% docs int_sales_crediting_partners_arr__revenue_type %}
Look at the first credit date for each revenue_stream_id, if the crediting date for this credit is after that date then stamped with 'existing product' else 'cross sell'
{% enddocs %}

{% docs int_sales_crediting_partners_arr__is_partner_credit_due %}
Boolean to determine if the partner is due credit --> 
if is_reseller then true
if the credit is a new busines credit then true
if the credit is an expansion credit and it's a new product being sold and the partner was invovled in sourcing the deal then true
else false
{% enddocs %}
