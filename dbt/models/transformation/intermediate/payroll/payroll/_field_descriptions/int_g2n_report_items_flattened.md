# int_g2n_report_items_flattened

{% docs int_g2n_report_items_flattened__contract_id %}
Reference to contract database
{% enddocs %}

{% docs int_g2n_report_items_flattened__contract_oid %}
Public contract identification
{% enddocs %}

{% docs int_g2n_report_items_flattened__g2n_report_id %}
Reference to g2n report database
{% enddocs %}

{% docs int_g2n_report_items_flattened__g2n_report_item_id %}
Unique key for each row
{% enddocs %}

{% docs int_g2n_report_items_flattened__base_salary %}
Base Salary is the initial rate of compensation an employee receives, excluding any additional benefits, bonuses, or allowances. 
It is the fixed amount of money paid to an employee before any deductions or additional earnings are applied.
Hourly contracts don't have a initial fixed rate and the base_salary value will show as zero
{% enddocs %}

{% docs int_g2n_report_items_flattened__employee_name %}
The name of employee as recorded in the payroll system
{% enddocs %}

{% docs int_g2n_report_items_flattened__employer_contribution %}
Employer contributions refer to the amounts paid by the employer towards benefits such as social security, health insurance, pension funds, and other statutory or voluntary benefits. 
These contributions are in addition to the employee's regular salary.
{% enddocs %}

{% docs int_g2n_report_items_flattened__employer_cost %}
Employer total cost is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances.
{% enddocs %}

{% docs int_g2n_report_items_flattened__eor_ops_severance_payout %}
This field represents any severance payments calculated by the EOR operations team that are due to an employee upon termination or resignation. 
It includes any legally mandated or contractually agreed severance amounts.
{% enddocs %}

{% docs int_g2n_report_items_flattened__eor_ops_vacation_accrual_payout %}
This field includes the payout for accrued vacation days as calculated by the EOR operations team. 
It represents the monetary value of unused vacation days that are paid out to the employee
{% enddocs %}

{% docs int_g2n_report_items_flattened__funding_amount %}
The funding amount is the total sum required to cover the payroll expenses for the current pay cycle, including gross salaries, employer contributions, and any additional costs.
{% enddocs %}

{% docs int_g2n_report_items_flattened__gross_pay %}
Gross pay is the total amount of money earned by an employee before any deductions. It includes the base salary, bonuses, allowances, and any other forms of compensation.
For hourly contracts, it is the hours worked times the hourly rate plus bonuses, allowances and other additions.
{% enddocs %}

{% docs int_g2n_report_items_flattened__net_pay %}
Net pay is the amount of money an employee takes home after all deductions have been made from the gross pay. 
This includes taxes, social security contributions, and other withholdings.
{% enddocs %}

{% docs int_g2n_report_items_flattened__not_paid_through_deel %}
This field indicates any amounts that are not processed through Deel's payroll system. 
It could include external payments or benefits managed outside of Deel.
{% enddocs %}

{% docs int_g2n_report_items_flattened__paid_through_deel %}
This field includes all amounts processed and paid through Deel's payroll system. 
It encompasses salaries, bonuses, and any other payments managed by Deel.
{% enddocs %}

{% docs int_g2n_report_items_flattened__total_severance_pay %}
Total severance pay is the cumulative amount of severance payments due to an employee. 
It includes all severance-related payouts calculated for the employee upon termination or resignation.
{% enddocs %}

{% docs int_g2n_report_items_flattened__created_at %}
Date when the g2n report item was created in database
{% enddocs %}

{% docs int_g2n_report_items_flattened__updated_at %}
Date when the g2n report item was updated last time in database
{% enddocs %}

{% docs int_g2n_report_items_flattened__bonus___country_specific %}
Bonus added as earnings to pay employee in specific countries
{% enddocs %}

{% docs int_g2n_report_items_flattened__eor_ops_employer_contributions %}
EOR employer contributions refer to the amounts paid by the employer towards benefits such as social security, health insurance, pension funds, and other statutory or voluntary benefits
{% enddocs %}

{% docs int_g2n_report_items_flattened__wage_additions___country_specific %}
Wage additions as earning to pay employees
{% enddocs %}

{% docs int_g2n_report_items_flattened__expense_reimbursement_not_taxable %}
Employee's expenses added to compensation
{% enddocs %}

{% docs int_g2n_report_items_flattened__net_addition %}
Net additions
{% enddocs %}

{% docs int_g2n_report_items_flattened__remote_working_expenses %}
Work from home or other remote working expenses paid by companies, usually added to gross pay 
{% enddocs %}

{% docs int_g2n_report_items_flattened__private_medical_insurance %}
Component of the health allowance. Private Medical Insurance is categorized in the payroll report as a Net Deduction and the matching allowance is normally allocated to Other Salary Accruals category with other allowances.
To differentiate the health allowance component from the other allowances, the Private Medical Insurance deduction is used downstream
{% enddocs %}

{% docs int_g2n_report_items_flattened__health_and_safety_training %}
Employer cost added by H&S team to G2N to be paid to providers. This cost is not added by Payroll team
{% enddocs %}

{% docs int_g2n_report_items_flattened___13th_14th_month %}
Addition of gross taxable earnings to regular salary, specific to certain countries and months
{% enddocs %}

{% docs int_g2n_report_items_flattened___bonus___other %}
One of the bonus components existent in G2N
{% enddocs %}

{% docs int_g2n_report_items_flattened___sign_on_bonus %}
Sign on bonus specific for some countries. It is one of the bonus components
{% enddocs %}

{% docs int_g2n_report_items_flattened___bonus_payment %}
One of the bonus components existent in G2N
{% enddocs %}

{% docs int_g2n_report_items_flattened___taxable_allowance___other %}
One of the allowance components existent in G2N
{% enddocs %}

{% docs int_g2n_report_items_flattened___allowance___other %}
One of the allowance components existent in G2N
{% enddocs %}

{% docs int_g2n_report_items_flattened___other_taxes_er %}
One of the employer contribution components. Can be used to calculate the eor_ops_employer_contributions field indirectly
{% enddocs %}

{% docs int_g2n_report_items_flattened___er___social_security %}
One of the employer contribution components, this one for social security. Can be used to calculate the eor_ops_employer_contributions field indirectly
{% enddocs %}

{% docs int_g2n_report_items_flattened___health__wellness_allowance %}
One of the health allowance components existent in G2N
{% enddocs %}

{% docs int_g2n_report_items_flattened__payroll_event_external_id %}
Reference to payroll event models
{% enddocs %}

{% docs int_g2n_report_items_flattened___remote_work_allowance %}
Allowance offered to contracts in specific countries
{% enddocs %}

{% docs int_g2n_report_items_flattened___life_insurance_benefit %}
Life insurance benefit
{% enddocs %}

{% docs int_g2n_report_items_flattened___expenses %}
Expense g2n component
{% enddocs %}

{% docs int_g2n_report_items_flattened___healthcare_benefit_in_kind %}
Healthcare benefit in kind g2n component
{% enddocs %}

{% docs int_g2n_report_items_flattened___life_insurance %}
Life insurance g2n component
{% enddocs %}

{% docs int_g2n_report_items_flattened___expenses_net %}
Expense G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___notice_pay %}
Notice pay G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___sales_commission_transaction_bonus %}
Sales commission bonus G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___allianz_health_ins %}
Health insurance G2N component 
{% enddocs %}

{% docs int_g2n_report_items_flattened___allianz_life_ins %}
Life insurance G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___allowance_txb %}
Allowance G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___er_rrsp %}
Pension G2N component 
{% enddocs %}

{% docs int_g2n_report_items_flattened___car_allowances %}
One type of allowance for multiples entities
{% enddocs %}

{% docs int_g2n_report_items_flattened___fixed_allowance %}
One type of allowance for multiples entities 
{% enddocs %}

{% docs int_g2n_report_items_flattened___childcare_allowance %}
One type of allowance for multiples entities
{% enddocs %}

{% docs int_g2n_report_items_flattened___meal_allowances %}
One type of allowance for multiples entities
{% enddocs %}

{% docs int_g2n_report_items_flattened___bik_deduction %}
Benefit in kind deducted in gross pay
{% enddocs %}

{% docs int_g2n_report_items_flattened___worker_and_contribution %}
Aggregate field resulting from a compilation of multiple worker and contribution fields beginning with the name 'EE -' 
{% enddocs %}

{% docs int_g2n_report_items_flattened___wfh_allowance %}
Work from home allowance G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___allowance %}
Allowance G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___child_care_and_education_allowance %}
Child care and education allowance G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___discretionary_bonus %}
Allowance component type for EOR Brazil
{% enddocs %}

{% docs int_g2n_report_items_flattened___gross_deduction %}
Deduction applied to gross pay
{% enddocs %}

{% docs int_g2n_report_items_flattened___phone_allowance_allowance %}
Phone allowance
{% enddocs %}

{% docs int_g2n_report_items_flattened___internet_allowance_allowance %}
Internet allowance
{% enddocs %}

{% docs int_g2n_report_items_flattened___net_pay_without_expenses %}
Net pay G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___vacation_pay_current_month %}
Vacation pay G2N component 
{% enddocs %}

{% docs int_g2n_report_items_flattened___odp_offset %}
G2N component for on demand payroll
{% enddocs %}

{% docs int_g2n_report_items_flattened___other_adjustments %}
Adjustment G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___g2n_subcategory_pay_rate %}
G2N items related that is part of the "g2n_subcategory_pay_rate" invoice category
{% enddocs %}

{% docs int_g2n_report_items_flattened___g2n_gross_deductions %}
G2N items related that is part of the "g2n_gross_deductions" invoice category
{% enddocs %}

{% docs int_g2n_report_items_flattened___allowance_non_taxable %}
Allowance non taxable G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___vacation_payout %}
VAcation payout G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___other_wage_additions %}
other wage addition G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___northern_allowance %}
Northern allowance G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___statutory_bonus %}
Statutory bonus G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___bonus %}
Bonus G2N component
{% enddocs %}

{% docs int_g2n_report_items_flattened___health__wellness_allowance_allowance %}
Health and Wellness Allowance component
{% enddocs %}