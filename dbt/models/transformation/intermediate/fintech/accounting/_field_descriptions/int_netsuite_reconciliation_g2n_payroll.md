# int_netsuite_reconciliation_g2n_payroll

{% docs int_netsuite_reconciliation_g2n_payroll__unique_key %}
Table unique key generated based on report_month, g2n_report_id & transaction_subsidiary_name
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__client_legal_entity_id %}
The id of the client legal entity from G2N
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__legal_entity_name %}
The name of the legal entity
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__country_code %}
2 letter country code
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__country_name %}
Name of the country, to be used for reporting
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__data_source %}
Union source: Netsuite or G2N
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__gross_pay %}
G2N data: total amount of money earned by an employee before any deductions
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__er_contribution %}
G2N data: amounts paid by the employer towards benefits in addition to the employee's regular salary
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__ee_contribution %}
G2N data: employee contribution: sum across contribution fields beginning with the name 'EE -'
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__sc_amount_net_payroll_liability %}
Netsuite data: sum of subsidiary_currency_amount for accounts in Net Payroll Liability group 
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__sc_amount_payroll_contributions_liability %}
Netsuite data: sum of subsidiary_currency_amount for accounts in Payroll Contributions liability group 
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__sc_amount_er_contributions_pl %}
Netsuite data: sum of subsidiary_currency_amount for accounts in ER Contributions PL group 
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__sc_amount_gross_salary_pl %}
Netsuite data: sum of subsidiary_currency_amount for accounts in Gross Salary PL group 
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__sc_amount_other %}
Netsuite data: sum of subsidiary_currency_amount for accounts that don't belong to the 4 payroll groups
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__to_deduct_balancing_figure_net_payroll %}
Netsuite data: sum of subsidiary_currency_amount payments for Net Payroll
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__to_deduct_balancing_figure_payroll_contributions %}
Netsuite data: sum of subsidiary_currency_amount payments for Payroll Contributions
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__sc_running_total_net_payroll_liability %}
Netsuite data: running sum of subsidiary_currency_amount for accounts in Net Payroll Liability group
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__sc_running_total_payroll_contributions_liability %}
Netsuite data: running sum of subsidiary_currency_amount for accounts in Payroll Contributions liability group
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__lag_sc_running_total_net_payroll_liability %}
Netsuite data: running sum of subsidiary_currency_amount for accounts in Net Payroll Liability group at the end of previous month
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__lag_sc_running_total_payroll_contributions_liability %}
Netsuite data: running sum of subsidiary_currency_amount for accounts in Payroll Contributions liability group at the end of previous month
{% enddocs %}

{% docs int_netsuite_reconciliation_g2n_payroll__report_month %}
Month of G2N report created_at / Netsuite transaction_date
{% enddocs %}
