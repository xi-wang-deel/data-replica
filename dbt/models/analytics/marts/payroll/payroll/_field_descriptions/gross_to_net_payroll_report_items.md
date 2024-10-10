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
Base Salary is the initial rate of compensation an employee receives, excluding any additional benefits, bonuses, or allowances. 
It is the fixed amount of money paid to an employee before any deductions or additional earnings are applied.
Hourly contracts don't have a initial fixed rate and the base_salary value will show as zero
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employee_name %}
The name of employee as recorded in the payroll system
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employer_contribution %}
Employer contributions refer to the amounts paid by the employer towards benefits such as social security, health insurance, pension funds, and other statutory or voluntary benefits. 
These contributions are in addition to the employee's regular salary.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employer_cost %}
Employer total cost is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances.
{% enddocs %}

{% docs gross_to_net_payroll_report_items__employer_other_liabilities %}
Include the employer's liabilities except employee's salary. It includes employer contributions and any other additional costs such as bonuses or allowances.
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
Gross pay is the total amount of money earned by an employee before any deductions. It includes the base salary, bonuses, allowances, and any other forms of compensation.
For hourly contracts, it is the hours worked times the hourly rate plus bonuses, allowances and other additions.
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

{% docs gross_to_net_payroll_report_items__bonus___country_specific %}
Bonus added as earnings to pay employee in specific countries
{% enddocs %}

{% docs gross_to_net_payroll_report_items__eor_ops_employer_contributions %}
EOR employer contributions refer to the amounts paid by the employer towards benefits such as social security, health insurance, pension funds, and other statutory or voluntary benefits
{% enddocs %}

{% docs gross_to_net_payroll_report_items__wage_additions___country_specific %}
Wage additions as earning to pay employees
{% enddocs %}

{% docs gross_to_net_payroll_report_items__expense_reimbursement_not_taxable %}
Employee's expenses added to compensation
{% enddocs %}

{% docs gross_to_net_payroll_report_items__net_addition %}
Net additions
{% enddocs %}

{% docs gross_to_net_payroll_report_items__remote_working_expenses %}
Work from home or other remote working expenses paid by companies, usually added to gross pay 
{% enddocs %}

{% docs gross_to_net_payroll_report_items__private_medical_insurance %}
Component of the health allowance. Private Medical Insurance is categorized in the payroll report as a Net Deduction and the matching allowance is normally allocated to Other Salary Accruals category with other allowances.
To differentiate the health allowance component from the other allowances, the Private Medical Insurance deduction is used downstream
{% enddocs %}

{% docs gross_to_net_payroll_report_items__health_and_safety_training %}
Employer cost added by H&S team to G2N to be paid to providers. This cost is not added by Payroll team
{% enddocs %}

{% docs gross_to_net_payroll_report_items___13th_14th_month %}
Addition of gross taxable earnings to regular salary, specific to certain countries and months
{% enddocs %}