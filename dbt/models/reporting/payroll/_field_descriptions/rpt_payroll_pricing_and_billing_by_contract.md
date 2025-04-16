# rpt_payroll_pricing_and_billing_by_contract

{% docs rpt_payroll_pricing_and_billing_by_contract__invoice_id %}
Primary key
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__invoice_oid %}
alphanumeric id (also used as slug name for invoice)
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__payroll_event_id %}
Reference to payroll event database
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__payroll_legal_entity_id %}
Reference to entity database
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__amount_usd_per_cycle %}
The amount in USD on the invoice per each cycle
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__avg_fee_per_employee %}
The average amount of fee per employee in pricing
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__avg_per_emp_invoice %}
The average amount of invoiced charge per employee per cycle
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__contracts_in_cycle %}
The count of contracts per cycle according to payroll processing database
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__count_cycles_in_invoice %}
The number of cycles that each invoice is charging
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__cycle_state %}
The state of payroll. It could be OPEN, LOCKED or CLOSED
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__invoice_line_item_description %}
Invoice line item description, explaining what was the item on the invoice is for
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__invoice_status %}
The status of the invoice. E.g, PAID.
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__invoice_type %}
The type of the invoice
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__total_employees %}
Number of active employees in the legal entity in this cycle. STARTES and LEAVERS are count as active employee
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__total_usd %}
The total amount of the invoice's line item in USD
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__cycle_end_date %}
Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__cycle_start_date %}
Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__expected_total_fee_per_cycle %}
expected total fee per cycle calculated using the billing inputs
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__fee %}
fee per employee based on the legacy pricing or new pricing
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__fee_leaver %}
Fee for handling termination per employee for an entity
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__fee_starter %}
Fee for handling onboarding pew new employee for an entity
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__is_minimum_monthly_fee %}
TRUE if the fee was the monthly minimum fee
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__leavers %}
Number of leaving employees in the legal entity in this cycle, is null for off-cycle
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__minimum_monthly_fee %}
Minimal monthly fee for a global payroll entity
{% enddocs %}

{% docs rpt_payroll_pricing_and_billing_by_contract__starters %}
Number of starting employees in the legal entity in this cycle, is null for off-cycle
{% enddocs %}
