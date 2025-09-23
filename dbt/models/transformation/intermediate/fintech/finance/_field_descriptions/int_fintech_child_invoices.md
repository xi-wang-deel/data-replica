## int_fintech_child_invoices

{% docs int_fintech_child_invoices__eor_immigration_services_lc %}
Revenue stream id ('38') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_immigration_services_usd %}
Revenue stream id ('38') realized by deel, in USD 
{% enddocs %}

{% docs int_fintech_child_invoices__late_payment_fee_lc %}
Revenue stream id ('17') realized by deel, in LC 
{% enddocs %}

{% docs int_fintech_child_invoices__late_payment_fee_usd %}
Revenue stream id ('17') realized by deel, in USD 
{% enddocs %}

{% docs int_fintech_child_invoices__netx_service_fee_lc %}
Revenue stream id ('112') realized by deel, in USD 
{% enddocs %}

{% docs int_fintech_child_invoices__netx_service_fee_usd %}
Revenue stream id ('112') realized by deel, in USD 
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

{% docs int_fintech_child_invoices__other_contractor_revenue_lc %}
Revenue stream id (134, 139) realized by deel, in LC 
{% enddocs %}

{% docs int_fintech_child_invoices__other_contractor_revenue_usd %}
Revenue stream id (134, 139) realized by deel, in USD 
{% enddocs %}

{% docs int_fintech_child_invoices__eor_management_fee_lc %}
Revenue stream id ('9') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_management_fee_usd %}
Revenue stream id ('9') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__eor_benefits_admin_lc %}
Revenue stream id ('10', '176', '177') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_benefits_admin_usd %}
Revenue stream id ('10', '176', '177') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__eor_benefits_share_lc %}
Revenue stream id ('41') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_benefits_share_usd %}
Revenue stream id ('41') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__eor_benefit_premium_lc %}
Revenue stream id ('147', '148') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_benefit_premium_usd %}
Revenue stream id ('147', '148') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__eor_offboarding_fee_lc %}
Revenue stream id ('57') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_offboarding_fee_usd %}
Revenue stream id ('57') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__eor_health_safety_training_fee_lc %}
Revenue stream id ('183') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__eor_health_safety_training_fee_usd %}
Revenue stream id ('183') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__refunded_revenue_lc %}
The invoice amount when status = 'refunded' and
(1) i.contract_id < 0 and i.contract_id != -229 (usually negative contracts are for revenue, the -229 is an exception)
or (2) type in ('SHIELD_PERCENTAGE_MANAGEMENT_FEE', 'GLOBAL_PAYROLL_FEES', 'MOBILITY_OFFCYCLE', 'US_PAYROLL_FEE')
{% enddocs %}

{% docs int_fintech_child_invoices__refunded_revenue_usd %}
The invoice amount_usd when status = 'refunded' and
 (1) i.contract_id < 0 and i.contract_id != -229 (usually negative contracts are for revenue, the -229 is an exception)
or (2) type in ('SHIELD_PERCENTAGE_MANAGEMENT_FEE', 'GLOBAL_PAYROLL_FEES', 'MOBILITY_OFFCYCLE', 'US_PAYROLL_FEE')
{% enddocs %}

{% docs int_fintech_child_invoices__total_gp_revenue_lc %}
Revenue revenue_category = 'Global payroll' realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__total_gp_revenue_usd %}
Revenue revenue_category = 'Global payroll' realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__us_payroll_fee_lc %}
Revenue revenue_category = 'US Payroll' realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__us_payroll_fee_usd %}
Revenue revenue_category = 'US Payroll' realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__mobility_fee_lc %}
Revenue revenue_category = 'Mobility' realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__mobility_fee_usd %}
Revenue revenue_category = 'Mobility' realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__peo_fee_lc %}
Revenue revenue_category = 'PEO Revenues' realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__peo_fee_usd %}
Revenue revenue_category = 'PEO Revenues' realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__other_eor_revenue_lc %}
Revenue revenue_category = 'EOR' -  eor_management_fee (9) realized by deel, in LC 
{% enddocs %}

{% docs int_fintech_child_invoices__other_eor_revenue_usd %}
Revenue revenue_category = 'EOR' -  eor_management_fee (9) realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__travel_insurance_revenue_lc %}
Revenue revenue_category = 'TravelInsurance' (stream_id 67 and 71) realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices__travel_insurance_revenue_usd %}
Revenue revenue_category = 'TravelInsurance' (stream_id 67 and 71) realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices__unallocated_diff_lc %}
Difference between revenue amount (lc) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount
{% enddocs %}

{% docs int_fintech_child_invoices__unallocated_diff_usd %}
Difference between revenue amount (USD) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount
{% enddocs %}

{% docs int_fintech_child_invoices__is_amount_lc_consistent %}
Booelan, true if abs(amount_diff) < 1
{% enddocs %}

{% docs int_fintech_child_invoices__is_amount_usd_consistent %}
Booelan, true if abs(amount_diff_usd) < 1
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

{% docs int_fintech_child_invoices__adjustment_vat_parent_lc %}
VAT amount, not in the invoice amount, from the invoice.adjustment
{% enddocs %}

{% docs int_fintech_child_invoices__adjustment_vat_child_lc %}
VAT amount, already considered in the invoice amount
For invoices.type = 'EOR_MANAGEMENT_FEE' line item
{% enddocs %}

{% docs int_fintech_child_invoices__employee_funding_lc %}
Total (LC) from invoice hourly report, types in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement')
{% enddocs %}

{% docs int_fintech_child_invoices__employee_funding_usd %}
Total (USD) from invoice hourly report, types in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement')
{% enddocs %}

{% docs int_fintech_child_invoices__gp_liability_lc %}
Total (LC) from invoice hourly report, types in ('gp_deel_liability')
{% enddocs %}
 
{% docs int_fintech_child_invoices__gp_liability_usd %}
Total (USD) from invoice hourly report, types in ('gp_deel_liability')
{% enddocs %}

{% docs int_fintech_child_invoices__employer_cost_lc %}
Total (LC) from invoice hourly report, types in ('employer_cost', 'pension', 'signing_bonus_employer_cost')
{% enddocs %}

{% docs int_fintech_child_invoices__employer_cost_usd %}
Total (USD) from invoice hourly report, types in ('employer_cost', 'pension', 'signing_bonus_employer_cost')
{% enddocs %}

{% docs int_fintech_child_invoices__eor_severance_lc %}
Total (LC) from invoice hourly report, types in ('severance') and without a deposit_id
{% enddocs %}

{% docs int_fintech_child_invoices__eor_severance_usd %}
Total (USD) from invoice hourly report, types in ('severance') and without a deposit_id
{% enddocs %}

{% docs int_fintech_child_invoices__eor_accrued_holiday_lc %}
Total (LC) from invoice hourly report, types in ('accrued_holiday') and without a deposit_id
{% enddocs %}

{% docs int_fintech_child_invoices__eor_accrued_holiday_usd %}
Total (USD) from invoice hourly report, types in ('accrued_holiday') and without a deposit_id
{% enddocs %}

{% docs int_fintech_child_invoices__eor_bonus_lc %}
Total (LC) from invoice hourly report, types in ('bonus', 'signing_bonus') and without a deposit_id
{% enddocs %}

{% docs int_fintech_child_invoices__eor_bonus_usd %}
Total (USD) from invoice hourly report, types in ('bonus', 'signing_bonus') and without a deposit_id
{% enddocs %}

{% docs int_fintech_child_invoices__eor_allowance_lc %}
Total (LC) from invoice hourly report, types in ('allowance') and without a deposit_id
{% enddocs %}
 
{% docs int_fintech_child_invoices__eor_allowance_usd %}
Total (USD) from invoice hourly report, types in ('allowance') and without a deposit_id
{% enddocs %}


{% docs int_fintech_child_invoices__eor_extra_month_lc %}
Total (LC) from invoice hourly report, types in ('13th_14th_month_salary') and without a deposit_id
{% enddocs %}
 
{% docs int_fintech_child_invoices__eor_extra_month_usd %}
Total (USD) from invoice hourly report, types in ('13th_14th_month_salary') and without a deposit_id
{% enddocs %}

{% docs int_fintech_child_invoices__others_lc %}
Total (LC) from invoice hourly report, all types not categorized
{% enddocs %}

{% docs int_fintech_child_invoices__not_payable_amount_lc %}
Total (LC) from invoice hourly report, when the type = 'not_payable'
{% enddocs %}

{% docs int_fintech_child_invoices__not_payable_amount_usd %}
Total (USD) from invoice hourly report, when the type = 'not_payable'
{% enddocs %}

{% docs int_fintech_child_invoices__others_usd %}
Total (USD) from invoice hourly report, all types not categorized
{% enddocs %}


{% docs int_fintech_child_invoices__to_contractor_balance_lc %}
Amount LC sent to the contractors balance, from payments.fact_transactions
{% enddocs %}

{% docs int_fintech_child_invoices__to_contractor_balance_usd %}
Amount USD sent to the contractors balance, from payments.fact_transactions
{% enddocs %}

{% docs int_fintech_child_invoices__salary_lc %}
Total (LC) from invoice hourly report, types in ('work')
{% enddocs %}

{% docs int_fintech_child_invoices__salary_usd %}
Total (USD) from invoice hourly report, types in ('work')
{% enddocs %}

{% docs int_fintech_child_invoices__wework_access_fee_revenue_lc %}
Total (LC) from invoice hourly report, types in ('WeWork Access Fee')
{% enddocs %}

{% docs int_fintech_child_invoices__wework_access_fee_revenue_usd %}
Total (USD) from invoice hourly report, types in ('WeWork Access Fee')
{% enddocs %}

{% docs int_fintech_child_invoices__hofy_equipment_revenue_lc %}
Total (LC) from invoice hourly report, types in ('hofyEquipment')
{% enddocs %}

{% docs int_fintech_child_invoices__hofy_equipment_revenue_usd %}
Total (USD) from invoice hourly report, types in ('hofyEquipment')
{% enddocs %}

{% docs int_fintech_child_invoices__premium_revenue_lc %}
Total (LC) from invoice hourly report, types in ('Premium') contractor SaaS subscription
{% enddocs %}

{% docs int_fintech_child_invoices__premium_revenue_usd %}
Total (USD) from invoice hourly report, types in ('Premium') contractor SaaS subscription
{% enddocs %}

{% docs int_fintech_child_invoices__backgroup_checks_revenue_lc %}
Total (LC) from revenue, types in ('Background Checks Fee')
{% enddocs %}

{% docs int_fintech_child_invoices__eor_termination_fee_lc %}
Total (LC) from revenue, types in ('Not SaaS EOR')
{% enddocs %}

{% docs int_fintech_child_invoices__eor_termination_fee_usd %}
Total (USD) from revenue, types in ('Not SaaS EOR')
{% enddocs %}

{% docs int_fintech_child_invoices__global_hr_consulting_fee_lc %}
Total (LC) from revenue, types in ('Global HR Consulting')
{% enddocs %}

{% docs int_fintech_child_invoices__global_hr_consulting_fee_usd %}
Total (USD) from invoice hourly report, types in ('Global HR Consulting')
{% enddocs %}

{% docs int_fintech_child_invoices__equity_fee_lc %}
Total (LC) from invoice hourly report, types in ('Equity')
{% enddocs %}

{% docs int_fintech_child_invoices__equity_fee_usd %}
Total (USD) from fact_revenues_base, types in ('Equity')
{% enddocs %}

{% docs int_fintech_child_invoices__deel_engage_fee_lc %}
Total (LC) from fact_revenues_base, types in ('Deel Engage')
{% enddocs %}

{% docs int_fintech_child_invoices__deel_engage_fee_usd %}
Total (USD) from fact_revenues_base, types in ('Deel Engage')
{% enddocs %}

{% docs int_fintech_child_invoices__deel_shield_fee_lc %}
Total (LC) from fact_revenues_base, from the shield invoice
{% enddocs %}

{% docs int_fintech_child_invoices__deel_shield_fee_usd %}
Total (USD) from fact_revenues_base, from the shield invoice
{% enddocs %}

{% docs int_fintech_child_invoices__deel_shield_fee_pct_mngmt_lc %}
Total (LC) from fact_revenues_base, from the invoice.type 'SHIELD_PERCENTAGE_MANAGEMENT_FEE'
{% enddocs %}

{% docs int_fintech_child_invoices__deel_shield_fee_pct_mngmt_usd %}
Total (USD) from fact_revenues_base, from the invoice.type 'SHIELD_PERCENTAGE_MANAGEMENT_FEE'
{% enddocs %}

{% docs int_fintech_child_invoices__consulting_services_fee_lc %}
Total (LC) from fact_revenues_base, types in ('Consulting Services')
{% enddocs %}

{% docs int_fintech_child_invoices__consulting_services_fee_usd %}
Total (USD) from fact_revenues_base, types in ('Consulting Services')
{% enddocs %}

{% docs int_fintech_child_invoices__backgroup_checks_revenue_usd %}
Total (USD) from fact_revenues_base, types in ('Background Checks Fee')
{% enddocs %}

{% docs int_fintech_child_invoices__custom_domain_dpa_equipment_fee_lc %}
Total (USD) from fact_revenues_base, types in ('Equipment', 'CustomDomain', 'DPA Agreement')
{% enddocs %}

{% docs int_fintech_child_invoices__custom_domain_dpa_equipment_fee_usd %}
Total (USD) from fact_revenues_base, types in ('Equipment', 'CustomDomain', 'DPA Agreement')
{% enddocs %}

{% docs int_fintech_child_invoices__other_revenue_lc %}
Total (USD) from fact_revenues_base, types in ('Other')
{% enddocs %}

{% docs int_fintech_child_invoices__other_revenue_usd %}
Total (USD) from fact_revenues_base, types in ('Other')
{% enddocs %}

{% docs int_fintech_child_invoices__eor_partner_fee_lc %}
When eor_type = 'Partner', there's a revenue share between deel and the partner.
This is not considered deel's revenue, but it's considered in the invoice amount.
The formula to calculate this is following: eor_management_fee_lc * (1 - eor_management_commission) / (eor_management_commission)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_partner_fee_usd %}
When eor_type = 'Partner', there's a revenue share between deel and the partner.
This is not considered deel's revenue, but it's considered in the invoice amount.
The formula to calculate this is following: eor_management_fee_usd * (1 - eor_management_commission) / (eor_management_commission)
{% enddocs %}

{% docs int_fintech_child_invoices__eor_exclusivity_fee_lc %}
"exclusive" contracts will not get management fee revenue on them until the exclusivity ends. 
This is why the management fee of invoices issued within the exclusivity period will not be in dbt_revenue.
The eor_exclusivity_fee_lc is the management_fee in lc from the invoice hourly report
{% enddocs %}

{% docs int_fintech_child_invoices__eor_exclusivity_fee_usd %}
"exclusive" contracts will not get management fee revenue on them until the exclusivity ends. 
This is why the management fee of invoices issued within the exclusivity period will not be in dbt_revenue.
The eor_exclusivity_fee_lc is the management_fee in USD from the invoice hourly report
{% enddocs %}

{% docs int_fintech_child_invoices__is_eor_contract_partner %}
When eor_type = 'Partner' there's a revenue share between deel and the partner.
{% enddocs %}

{% docs int_fintech_child_invoices___fivetran_synced %}
Timestamp of when the record was synced via Fivetran, from base_invoices
{% enddocs %}

{% docs int_fintech_child_invoices___shield_issued_at %}
Timestamp of when the shield has been issued.
{% enddocs %}

{% docs int_fintech_child_invoices__service_period_at %}
Timestamp indicating the service period associated.
{% enddocs %}

{% docs int_fintech_child_invoices__peo_payroll_cost_lc %}
Invoice amount (LC) when invoice_line_item = 'PEO_PAYROLL_COST'
{% enddocs %}

{% docs int_fintech_child_invoices__peo_payroll_cost_usd %}
Invoice amount (USD) when invoice_line_item = 'PEO_PAYROLL_COST'
{% enddocs %}

{% docs int_fintech_child_invoices__prepaid_funding_amount_lc %}
Invoice amount (LC) when invoice.type = 'PREPAID_BILLING_FUNDING_STATEMENT'
{% enddocs %}

{% docs int_fintech_child_invoices__prepaid_funding_amount_usd %}
Invoice amount (USD) when invoice.type = 'PREPAID_BILLING_FUNDING_STATEMENT'
{% enddocs %}

{% docs int_fintech_child_invoices__pass_through_expense_amount_lc %}
Invoice Amount (LC) for invoice_line_item.type = ‘OFFICE_SOLUTION_COST’
 or invoice type = 'US_PAYROLL'
These are invoices where Deel pays a client cost without generating any additional revenue.
{% enddocs %}

{% docs int_fintech_child_invoices__pass_through_expense_amount_usd %}
Invoice Amount (USD) for invoice_line_item.type = ‘OFFICE_SOLUTION_COST’
or invoice type = 'US_PAYROLL'
These are invoices where Deel pays a client cost without generating any additional revenue.
{% enddocs %}

{% docs int_fintech_child_invoices__credit_at_child_level_lc %}
Invoice amount (LC) when invoice_hourly_report.type = 'gp_add_on_fee'
{% enddocs %}

{% docs int_fintech_child_invoices__credit_at_child_level_usd %}
Invoice amount (USD) when invoice_hourly_report.type = 'gp_add_on_fee'
{% enddocs %}

{% docs int_fintech_child_invoices__deferred_revenue_lc %}
Deferred revenue refers to invoice hourly report amounts that has not yet been recognized in the revenue tables but will be recorded in the upcoming months.
It is already included in the invoice and its recognition is spread over time. All deferred revenue follows a 12-month recognition window, where each month 1/12 of the revenue is recognized
{% enddocs %}

{% docs int_fintech_child_invoices__deferred_revenue_usd %}
Deferred revenue refers to invoice hourly report amounts that has not yet been recognized in the revenue tables but will be recorded in the upcoming months.
It is already included in the invoice and its recognition is spread over time. All deferred revenue follows a 12-month recognition window, where each month 1/12 of the revenue is recognized
{% enddocs %}

{% docs int_fintech_child_invoices__manual_invoices_revenue_lc %}
Revenue from invoices that were uploaded manually in fact_revenues, without the invoice_id. For these invoices we'll allocate the full invoice amount to manual_invoices_revenue
{% enddocs %}

{% docs int_fintech_child_invoices__manual_invoices_revenue_usd %}
Revenue from invoices that were uploaded manually in fact_revenues, without the invoice_id. For these invoices we'll allocate the full invoice amount to manual_invoices_revenue
{% enddocs %}

{% docs int_fintech_child_invoices__local_tax_reimbursement_fee_lc %}
Amount from invoice line item = LOCAL_TAX_REIMBURSEMENT_FEE
{% enddocs %}

{% docs int_fintech_child_invoices__local_tax_reimbursement_fee_usd %}
Amount USD from invoice line item = LOCAL_TAX_REIMBURSEMENT_FEE
{% enddocs %}

{% docs int_fintech_child_invoices__outstanding_balance_lc %}
Invoice amount (LC) when invoice.contract_id = -217
{% enddocs %}

{% docs int_fintech_child_invoices__outstanding_balance_usd %}
Invoice amount (USD) when invoice.contract_id = -217
{% enddocs %}

{% docs int_fintech_child_invoices__prepaid_funding_statement_lc %}
Invoice amount (LC) when invoice.contract_id = -251
{% enddocs %}

{% docs int_fintech_child_invoices__prepaid_funding_statement_usd %}
Invoice amount (USD) when invoice.contract_id = -251
{% enddocs %}

{% docs int_fintech_child_invoices__deel_it_revenue_lc %}
Revenue from Deel IT services in local currency
{% enddocs %}

{% docs int_fintech_child_invoices__deel_it_revenue_usd %}
Revenue from Deel IT services in USD
{% enddocs %}

{% docs deel_it_deferred_revenue_lc %}
Deferred Revenues from Deel IT is LC
{% enddocs %}

{% docs deel_it_deferred_revenue_usd %}
Deferred Revenues from Deel USD is LC
{% enddocs %}