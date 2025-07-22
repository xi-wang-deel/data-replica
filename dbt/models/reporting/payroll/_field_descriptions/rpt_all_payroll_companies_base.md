# rpt_all_payroll_companies_base

{% docs rpt_all_payroll_companies_base__unique_key %}
Table unique key
{% enddocs %}

{% docs rpt_all_payroll_companies_base__month %}
Reporting month
{% enddocs %}

{% docs rpt_all_payroll_companies_base__company_name %}
Name of the company
{% enddocs %}

{% docs rpt_all_payroll_companies_base__subsidiary_name %}
Subsidiary name. Could be Deel product like EOR or GP or name of the acquired company subsidiary. 
{% enddocs %}

{% docs rpt_all_payroll_companies_base__country %}
Payroll Country
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_organizations %}
Number of active organizations in reporting month
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_entities %}
Number of active entities in the reporting month
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_employees %}
Number of contracts in the reporting month
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_payslips %}
Number of payslips in the reporting month
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_regular_payslips %}
Number of payslips for REGULAR cycles in the reporting month. 
For non-Deel companies, it will be the same amount as count payslips 
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_offcycle_payslips %}
Number of payslips for OFF CYCLES in the reporting month. 
For non-Deel companies, it will be null since cannot differentiate the type of the cycle 
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_cycles %}
Number of payroll cycles in the reporting month
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_regular_cycles %}
Number of payroll REGULAR cycles in the reporting month.
For non-Deel companies, it will be the same amount as count cycles
{% enddocs %}

{% docs rpt_all_payroll_companies_base__count_offcycles %}
Number of payroll OFF CYCLES in the reporting month.
For non-Deel companies, it will be null since cannot differentiate the type of the cycle
{% enddocs %}

{% docs rpt_all_payroll_companies_base__is_sgp_insource_org %}
TRUE to identify metrics related to organization with SGP Insource tag name in admin
{% enddocs %}

{% docs rpt_all_payroll_companies_base__is_paygroup_org %}
TRUE to identify metrics related to organization with Pay Group tags in admin
{% enddocs %}

