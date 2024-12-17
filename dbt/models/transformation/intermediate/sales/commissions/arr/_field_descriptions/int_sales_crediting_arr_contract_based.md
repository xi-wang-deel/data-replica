# int_sales_crediting_arr_contract_based

{% docs int_sales_crediting_arr_contract_based__uid %}
uid generated from organization_id, contract_id, crediting_value_rule
{% enddocs %}


{% docs int_sales_crediting_arr_contract_based__organization_id %}
The organization that has paid for the product
{% enddocs %}

{% docs int_sales_crediting_arr_contract_based__contract_id %}
The contract associated with the invoice that was used to pay for the product
{% enddocs %}

{% docs int_sales_crediting_arr_contract_based__contract_category %}
Contract category can be eor, contractor, shield or organization when there is no contract id
{% enddocs %}

{% docs int_sales_crediting_arr_contract_based__revenue_stream_id %}
The revenue stream ID as defined in the revenue tables
{% enddocs %}

{% docs int_sales_crediting_arr_contract_based__crediting_value_rule %}
The sales specific crediting rule: eor_exclusivity, shield_payg, gp_payroll_funding_fee, legal_equity, shield_fixed, eor_mobility, eor_benefits, premium, gp_payroll_employee_fee, peo,engage, hris, us_payroll, contractor_services, background_checks, entity_setup, contractor, contractor_yc_discount, eor_deel pr legal_consulting
{% enddocs %}

{% docs int_sales_crediting_arr_contract_based__crediting_date %}
The date used to determine which month to credit the rep. This is either the invoice issued or paid date depending on the product. The definition of which is written in the sales rep contracts. For those that are credited on paid_at it takes the invoice paid at date if the invoice is paid within 48 hours. If it takes longer than this then we take the money_recieved_at date. This is to make sure we only credit when we have the money 
{% enddocs %}

{% docs int_sales_crediting_arr_contract_based__crediting_mrr %}
The usd mrr amount to be used in the compensation calculations for the rep.
{% enddocs %}
