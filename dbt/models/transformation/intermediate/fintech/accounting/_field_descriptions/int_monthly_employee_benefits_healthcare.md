# int_monthly_employee_benefits_healthcare

{% docs int_monthly_employee_benefits_healthcare__unique_key %}
Table unique key generated based on contract_oid, reported_month, provider & plan
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__eor_legal_name %}
EOR legal entity name
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__source %}
Data source type - depending on what columns in the GSheet we are using
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__match_case_description %}
Description of the match between ThanksBen, Allianz and invoice records based on contract OID and month
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__reconciliation_case_description %}
Description of the reconciliation case between ThanksBen, Allianz and invoice
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__group_description %}
Reconciliation grouping for identifying problem areas
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__number_of_duplicate_records %}
Number of extra records in the source table that were an exact match with the record
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__number_of_adult_dependents_on_plan %}
Number of dependent adults linked to employee's plan
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__number_of_child_dependents_on_plan %}
Number of dependent children linked to employee's plan
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__exchange_rate %}
Conversion rate between local and base currencies
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__invoice_health_allowance_plan_cost %}
Invoiced cost for the health allowance plan in local currency, 100% of the original total
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__invoice_health_allowance_markup %}
5% of the original total invoiced cost in local currency for the health allowance plan
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__invoice_net_amount %}
Invoice amount in local currency without the markup (5%)
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__invoice_health_allowance_plan_cost_usd %}
Invoiced cost in usd for the health allowance plan, 100% of the original total
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__invoice_health_allowance_markup_usd %}
5% of the original total invoiced cost in usd for the health allowance plan
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__invoice_net_amount_usd %}
Invoice amount in usd without the markup (5%)
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__full_contract_coverage_cost_usd %}
Full cost of health insurance plan including dependants, USD
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__allianz_fee_usd %}
5 USD fixed fee (unless total cost reported by allianz is <= 0)
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__allianz_net_amount %}
Allianz amount with fee (5 USD)
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__is_valid_contract_oid %}
Boolean, True if contract oid is filled and normal-format, not number-like
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__is_allianz_contract_reconciled %}
Boolean, True if allianz and contract amounts are within 6USD range between each other
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__is_invoice_contract_reconciled %}
Boolean, True if invoice and contract amounts are within 6USD range between each other
{% enddocs %}

{% docs int_monthly_employee_benefits_healthcare__is_invoice_allianz_reconciled %}
Boolean, True if allianz and invoice amounts are within 6USD range between each other
{% enddocs %}
