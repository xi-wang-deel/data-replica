# int_sales_crediting_arr_core

{% docs int_sales_crediting_arr_core__uid %}
uid generated from organization_id, crediting_value_rule and contract_id
{% enddocs %}

{% docs int_sales_crediting_arr_core__crediting_date %}
This takes the invoice paid at date if the invoice is paid within 48 hours. If it takes longer than this then we take the money_recieved_at date. This is to make sure we only credit when we have the money 
{% enddocs %}
