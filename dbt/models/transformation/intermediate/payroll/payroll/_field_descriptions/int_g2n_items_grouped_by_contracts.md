# int_g2n_items_grouped_by_contracts

{% docs int_g2n_items_grouped_by_contracts__unique_key %}
Table PK. Concat of contract id and g2n report id
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__contract_id %}
Reference to contract table
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__contract_oid %}
Hashed ID for the contract, used on Deel Platform
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__g2n_report_id %}
Reference to G2NReport table
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__organization_id %}
Reference to organization table
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__payroll_event_external_id %}
ID of payroll cycle
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__payroll_legal_entity_id %}
Reference to entity database
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__base_salary %}
Base Salary is the initial rate of compensation an employee receives, excluding any additional benefits, bonuses, or allowances. 
It is the fixed amount of money paid to an employee before any deductions or additional earnings are applied.
Hourly contracts don't have a initial fixed rate and the base_salary value will show as zero
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__compensation_currency %}
Currency chosen by the contract in the term of employment to receive the money
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__employee_name %}
The name of employee as recorded in the payroll system
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__employer_contribution %}
Employer contributions refer to the amounts paid by the employer towards benefits such as social security, health insurance, pension funds, and other statutory or voluntary benefits. 
These contributions are in addition to the employee's regular salary.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__employer_cost %}
Employer total cost is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__employer_other_liabilities %}
Include the employer's liabilities except employee's salary. It includes employer contributions and any other additional costs such as bonuses or allowances.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__eor_ops_severance_payout %}
This field represents any severance payments calculated by the EOR operations team that are due to an employee upon termination or resignation. 
It includes any legally mandated or contractually agreed severance amounts.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__eor_ops_vacation_accrual_payout %}
This field includes the payout for accrued vacation days as calculated by the EOR operations team. 
It represents the monetary value of unused vacation days that are paid out to the employee
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__experience_type %}
Identifies the type of experience (GP or EOR) these settings refer to
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__funding_amount %}
The funding amount is the total sum required to cover the payroll expenses for the current pay cycle, including gross salaries, employer contributions, and any additional costs.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__gross_pay %}
Gross pay is the total amount of money earned by an employee before any deductions. It includes the base salary, bonuses, allowances, and any other forms of compensation.
For hourly contracts, it is the hours worked times the hourly rate plus bonuses, allowances and other additions.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__net_pay %}
Net pay is the amount of money an employee takes home after all deductions have been made from the gross pay. 
This includes taxes, social security contributions, and other withholdings.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__not_paid_through_deel %}
This field indicates any amounts that are not processed through Deel's payroll system. 
It could include external payments or benefits managed outside of Deel.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__paid_through_deel %}
This field includes all amounts processed and paid through Deel's payroll system. 
It encompasses salaries, bonuses, and any other payments managed by Deel.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__payroll_legal_entity_country_code %}
Payroll legal entity country code in alpha-2 format
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__payroll_legal_entity_name %}
Payroll legal entity name
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__total_severance_pay %}
Total severance pay is the cumulative amount of severance payments due to an employee. 
It includes all severance-related payouts calculated for the employee upon termination or resignation.
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__created_at %}
Date when the g2n report item was created in database
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__cycle_end_date %}
Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__cycle_start_date %}
Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs int_g2n_items_grouped_by_contracts__updated_at %}
Date when the g2n report item was updated last time in database
{% enddocs %}
