# int_gainsight_success_plan_by_product

{% docs int_gainsight_success_plan_by_product__product %}
Success plan product - extracted from the product specific fields, such as sales_price_cpq_peo. It is not available for each success plan.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__sales_expected_total_quantity %}
Total expected sales quantity. Auto-populated from Salesforce. Unpivoted from product specific total expected sales quantities.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__obm_expected_first_pay_cycle_quantity %}
First pay-cycle expected based on the OBM's input. Unpivoted from product specific total expected sales quantities.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__sales_price_cpq %}
Sales price in the first year from CPQ. Auto-populated from Salesforce. Unpivoted from product specific sales price in the first year from CPQ.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__sales_expected_first_pay_cycle_quantity %}
First pay-cycle expected based on Order Form commitment. Auto-populated from Salesforce. Unpivoted from product specific total expected sales quantities.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__obm_expected_first_pay_cycle_mrr %}
Calculated field by product for the first cycle's expected MRR from the OBM's perspective. It is determined by multiplying the OBM first pay cycle quantity by the sales price.
{% enddocs %}