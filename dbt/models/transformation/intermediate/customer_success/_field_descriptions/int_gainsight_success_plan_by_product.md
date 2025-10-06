# int_gainsight_success_plan_by_product

{% docs int_gainsight_success_plan_by_product__primary_product_code %}
Primary product code associated with the success plan.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__obm_expected_first_pay_cycle_mrr %}
Calculated field by product for the first cycle's expected MRR from the OBM's perspective. It is determined by multiplying the OBM first pay cycle quantity by the sales price.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__days_obm_assigned_to_first_status_movement %}
Number of days between Created Date and First Status Movement Date.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__first_status_movement_date %}
Date when the success plan first moved status in 'Not Started Yet' / 'Not Started Yet OLD' to 'Planned' / 'Planned OLD' / 'In Progress'.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__payroll_kickoff_date %}
Reference date to be used for payroll contract attribution, depending on the success plan type:
* PEO: First PEO Regular Cycle Start Date.
* GP, Embedded Payroll, Managed USP: First Regular Approved Cycle Start Date.
{% enddocs %}