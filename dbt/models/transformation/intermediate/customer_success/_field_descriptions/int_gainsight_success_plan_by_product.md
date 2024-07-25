
# int_gainsight_success_plan_by_product

{% docs int_gainsight_success_plan_by_product__product %}
Success plan product - extracted from the product specific fields, such as sales_price_cpq_peo. It is not available for each success plan.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__sales_expected_total_quantity %}
Total expected sales quantity. Auto-populated from Salesforce. Unpivoted from product specific total expected sales quantities.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__employees_onboarded %}
Number of employees onboarded. Unpivoted from product specific number of employees onboarded.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__sales_price_cpq %}
Sales price in the first year from CPQ. Auto-populated from Salesforce. Unpivoted from product specific sales price in the first year from CPQ.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__sales_expected_first_pay_cycle_quantity %}
First paycycle expected sales quantity. Auto-populated from Salesforce. Unpivoted from product specific total expected sales quantities.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__initial_mrr_sales %}
Calculated field by product for the expected MRR from a sales perspective. It is determined by multiplying the expected quantity for the first pay cycle by the sales price.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__initial_mrr_obm %}
Calculated field by product for the expected MRR from a OBM perspective. It is determined by multiplying the onboarded employees by the sales price.
{% enddocs %}