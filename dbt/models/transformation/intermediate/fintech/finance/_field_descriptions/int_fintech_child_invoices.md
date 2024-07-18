## int_fintech_child_invoices

{% docs int_fintech_child_invoices__adjusted_shield_parent_invoice_id %}
Child invoices with payment_method = 'internal' have 2 parent invoices: the 'normal' parent_invoice and the msa parent invoice (shield_parent_invoice_id)
When aggregating shield invoices, we should almost always use the shield_parent_invoice_id.
The adjusted_shield_parent_invoice_id will use the shield_parent_invoice_id for internal invoices and the parent_invoice_id for the rest. 
{% enddocs %}

{% docs int_fintech_child_invoices__shield_child_invoice_id %}
invoice_id of shield child invoice linked through shield_msa_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices__shield_parent_invoice_id %}
parent_invoice_id of shield child invoice linked through shield_msa_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices__shield_contract_id %}
Contract_id of shield child invoice linked through shield_msa_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices__shield_payment_method %}
Payment method of shield child invoice linked through shield_msa_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices__shield_amount %}
Invoice amount of shield child invoice linked through shield_msa_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices__shield_amount_usd %}
Invoice amount usd of shield child invoice linked through shield_msa_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices__deel_shield_fee_lc %}
Revenue stream id ('5') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__deel_shield_fee_usd %}
Revenue stream id ('5') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__eor_immigration_services_lc %}
Revenue stream id ('38') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_immigration_services_usd %}
Revenue stream id ('38') realized by deel, in USD 
{% enddocs %}

{% docs int_fintech_child_invoices__contractor_saas_fees_revenue_lc %}
Revenue stream id ('28') realized by deel, in LC 
{% enddocs %}

{% docs int_fintech_child_invoices__contractor_saas_fees_revenue_usd %}
Revenue stream id ('28') realized by deel, in USD 
{% enddocs %}

{% docs int_fintech_child_invoices__contractor_service_fees_revenue_lc %}
Revenue stream id ('29') realized by deel, in LC 
{% enddocs %}

{% docs int_fintech_child_invoices__contractor_service_fees_revenue_usd %}
Revenue stream id ('29') realized by deel, in USD 
{% enddocs %}

{% docs int_fintech_child_invoices__eor_management_fee_lc %}
Revenue stream id ('9') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_management_fee_usd %}
Revenue stream id ('9') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__total_gp_revenue_lc %}
Revenue revenue_category = 'Global payroll' realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__total_gp_revenue_usd %}
Revenue revenue_category = 'Global payroll' realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__other_eor_revenue_lc %}
Revenue revenue_category = 'EOR' -  eor_management_fee (9) realized by deel, in LC 
{% enddocs %}

{% docs int_fintech_child_invoices__other_eor_revenue_usd %}
Revenue revenue_category = 'EOR' -  eor_management_fee (9) realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__amount_diff_lc %}
Difference between revenue amount (lc) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount
{% enddocs %}

{% docs int_fintech_child_invoices__amount_diff_usd %}
Difference between revenue amount (USD) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount
{% enddocs %}

{% docs int_fintech_child_invoices__is_amount_lc_consistent %}
Booelan, true if abs(amount_diff) < 1
{% enddocs %}

{% docs int_fintech_child_invoices__is_amount_usd_consistent %}
Booelan, true if abs(amount_diff_usd) < 1
{% enddocs %}

{% docs int_fintech_child_invoices__contract_aggregation %}
EOR, GP or IC. Logic copied from revenue looker dashboard
{% enddocs %}

{% docs int_fintech_child_invoices__is_contractor_balances_invoice %}
Boolean, true if invoice is from contract_aggregation = 'ic' and invoice is in fact_transaction
{% enddocs %}

{% docs int_fintech_child_invoices__deposit_lc %}
Total (LC) from invoice hourly report, types in ('gp_deposit', 'deposit')
{% enddocs %}

{% docs int_fintech_child_invoices__deposit_usd %}
Total (USD) from invoice hourly report, types in ('gp_deposit', 'deposit')
{% enddocs %}

{% docs int_fintech_child_invoices__employee_funding_lc %}
Total (LC) from invoice hourly report, types in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement')
{% enddocs %}

{% docs int_fintech_child_invoices__employee_funding_usd %}
Total (USD) from invoice hourly report, types in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement')
{% enddocs %}

{% docs int_fintech_child_invoices__employer_cost_lc %}
Total (LC) from invoice hourly report, types in ('employer_cost', 'pension', 'signing_bonus_employer_cost')
{% enddocs %}

{% docs int_fintech_child_invoices__employer_cost_usd %}
Total (USD) from invoice hourly report, types in ('employer_cost', 'pension', 'signing_bonus_employer_cost')
{% enddocs %}

{% docs int_fintech_child_invoices__others_lc %}
Total (LC) from invoice hourly report, all types not categorized
{% enddocs %}

{% docs int_fintech_child_invoices__others_usd %}
Total (USD) from invoice hourly report, all types not categorized
{% enddocs %}

{% docs int_fintech_child_invoices__salary_lc %}
Total (LC) from invoice hourly report, types in ('work')
{% enddocs %}

{% docs int_fintech_child_invoices__salary_usd %}
Total (USD) from invoice hourly report, types in ('work')
{% enddocs %}
