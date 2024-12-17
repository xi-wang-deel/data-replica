# int_sales_crediting_arr_incremental_based

{% docs int_sales_crediting_arr_incremental_based__uid %}
uid generated from organization_id, crediting_value_rule, invoice_id adn the month of credit
{% enddocs %}

{% docs int_sales_crediting_arr_incremental_based__crediting_date %}
This takes the invoice paid at date if the invoice is paid within 48 hours. If it takes longer than this then we take the money_recieved_at date. This is to make sure we only credit when we have the money 
{% enddocs %}
