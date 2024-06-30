# gross_to_net_payroll_report_items

{% docs gross_to_net_payroll_report_items__contract_id %}
Reference to contract database
{% enddocs %}

{% docs gross_to_net_payroll_report_items__contract_oid %}
Public contract identification
{% enddocs %}

{% docs gross_to_net_payroll_report_items__g2n_report_id %}
Reference to g2n report database
{% enddocs %}

{% docs gross_to_net_payroll_report_items__g2n_report_item_id %}
Unique key for each row
{% enddocs %}

{% docs gross_to_net_payroll_report_items__base_salary %}
The base salary is the fixed amount of money paid to an employee before any bonuses, allowances, or deductions. 
It is typically expressed as an annual or monthly figure and does not include additional compensation such as overtime or bonuses
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employee_bonuses_and_allowances %}
It is the sum of bonuses and allowances pre-tax and deductions the employee receives.
The field is calculated by the following equation (gross_pay - base_salary - gross_deduction)
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employee_deductions_and_taxes %}
It is the total of employee deduction and taxes (income taxes and other taxes)
The field is calculated by the following equation (gross_pay - net_pay)
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employee_income_tax %}
Employee income tax
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employee_name %}
The name of employee as recorded in the payroll system
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employer_contribution %}
Employer contributions refer to the amounts paid by the employer towards benefits such as social security, health insurance, pension funds, and other statutory or voluntary benefits. 
These contributions are in addition to the employee's gross salary.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employer_total_liabilities %}
Employer total liabilities is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__eor_ops_severance_payout %}
This field represents any severance payments calculated by the EOR operations team that are due to an employee upon termination or resignation. 
It includes any legally mandated or contractually agreed severance amounts.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__eor_ops_vacation_accrual_payout %}
This field includes the payout for accrued vacation days as calculated by the EOR operations team. 
It represents the monetary value of unused vacation days that are paid out to the employee
{% enddocs %}

{% docs gross_to_net_payroll_report_items__funding_amount %}
The funding amount is the total sum required to cover the payroll expenses for the current pay cycle, including gross salaries, employer contributions, and any additional costs.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__gross_pay %}
Gross pay is the total amount of money earned by an employee before any deductions. It includes the base salary, bonuses, allowances, and any other forms of compensation
{% enddocs %}

{% docs gross_to_net_payroll_report_items__net_pay %}
Net pay is the amount of money an employee takes home after all deductions have been made from the gross pay. 
This includes taxes, social security contributions, and other withholdings.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__not_paid_through_deel %}
This field indicates any amounts that are not processed through Deel's payroll system. 
It could include external payments or benefits managed outside of Deel.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__paid_through_deel %}
This field includes all amounts processed and paid through Deel's payroll system. 
It encompasses salaries, bonuses, and any other payments managed by Deel.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__total_severance_pay %}
Total severance pay is the cumulative amount of severance payments due to an employee. 
It includes all severance-related payouts calculated for the employee upon termination or resignation.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__created_at %}
Date when the g2n report item was created in database
{% enddocs %}

{% docs gross_to_net_payroll_report_items__updated_at %}
Date when the g2n report item was updated last time in database
{% enddocs %}
