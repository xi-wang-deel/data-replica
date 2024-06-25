## int_fintech_child_invoices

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

{% docs int_fintech_child_invoices__contractor_saas_fees_revenue_lc %}
Revenue stream id ('28') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__contractor_service_fees_revenue_lc %}
Revenue stream id ('29') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__total_contractor_fees_revenue_lc %}
Revenue_category = 'Contractor fees' realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_revenue_lc %}
Revenue stream id ('9') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_benefits_admin_revenue_lc %}
Revenue stream id ('10') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_benefits_share_revenue_lc %}
Revenue stream id ('41') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_collection_fee_revenue_lc %}
Revenue stream id ('56') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_off_boarding_revenue_lc %}
Revenue stream id ('57') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_cycle_payroll_revenue_lc %}
Revenue stream id ('58') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_setup_revenue_lc %}
Revenue stream id ('59') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_wet_ink_revenue_lc %}
Revenue stream id ('60') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_foreign_currency_revenue_lc %}
Revenue stream id ('62') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__total_eor_revenue_lc %}
revenue_category = 'EOR' realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs int_fintech_child_invoices__amount_diff %}
Difference between revenue amount (lc) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount
{% enddocs %}

{% docs int_fintech_child_invoices__is_amount_consistent %}
Booelan, true if abs(amount_diff) < 1
{% enddocs %}

{% docs int_fintech_child_invoices__is_fee_invoice %}
Boolean, true if invoice has hourly report fee
{% enddocs %}