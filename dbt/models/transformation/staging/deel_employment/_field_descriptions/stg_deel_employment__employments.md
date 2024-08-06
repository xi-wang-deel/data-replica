# stg_deel_employment__employments

{% docs stg_deel_employment__employments__client_team_id %}
ID of client team
{% enddocs %}

{% docs stg_deel_employment__employments__contract_oid %}
Hashed ID for contracts
{% enddocs %}

{% docs stg_deel_employment__employments__cost_center_id %}
Optional external ID for cost center of the employee associated with the employment
{% enddocs %}

{% docs stg_deel_employment__employments__employee_id %}
Reference to employee table
{% enddocs %}

{% docs stg_deel_employment__employments__employment_id %}
Table PK
{% enddocs %}

{% docs stg_deel_employment__employments__eor_contract_id %}
Reference to eor contract table
{% enddocs %}

{% docs stg_deel_employment__employments__gp_contract_id %}
External ID of employment contract, in case employment refers to GP employee
{% enddocs %}

{% docs stg_deel_employment__employments__icp_id %}
Reference to icp table
{% enddocs %}

{% docs stg_deel_employment__employments__payroll_legal_entity_id %}
Reference to legal entity table
{% enddocs %}

{% docs stg_deel_employment__employments__email %}
Employee email
{% enddocs %}

{% docs stg_deel_employment__employments__email_type %}
Define is the employee email is 'personal' or 'work' type
{% enddocs %}

{% docs stg_deel_employment__employments__employee_number %}
Optional identifier of the employee, commonly used in payroll softwares
{% enddocs %}

{% docs stg_deel_employment__employments__employment_country %}
The country where the employee is officially employed and where their employment contract is governed.
This is the jurisdiction that dictates the labor laws, tax regulations, and employment standards applicable to the employee
{% enddocs %}

{% docs stg_deel_employment__employments__employment_state %}
The state where the employee is officially employed and where their employment contract is governed.
{% enddocs %}

{% docs stg_deel_employment__employments__employment_status %}
The employment status could be:
1. active: The employee is currently working and fully integrated into the company's operations
2. ended: The employment relationship has been terminated, and the employee is no longer working for the company
3. onboarding: The employee is in the process of completing pre-employment requirements and transitioning to active status
{% enddocs %}

{% docs stg_deel_employment__employments__has_work_visa %}
Flag identifying if the employment includes a work visa
{% enddocs %}

{% docs stg_deel_employment__employments__icp_status %}
""
{% enddocs %}

{% docs stg_deel_employment__employments__is_migrated_from_previous_payroll_provider %}
""
{% enddocs %}

{% docs stg_deel_employment__employments__is_registered_by_icp %}
Flag identifying if the employment was register by the corresponding ICP
{% enddocs %}

{% docs stg_deel_employment__employments__is_start_date_finalized %}
""
{% enddocs %}

{% docs stg_deel_employment__employments__pto_yearly_allowance %}
Number of vacation days the employee has left in the current year
{% enddocs %}

{% docs stg_deel_employment__employments__created_at %}
Record creation timestamp
{% enddocs %}

{% docs stg_deel_employment__employments__deel_payroll_start_date %}
The Deel payroll start date is the day when Deel starts to manage the payroll for this employee
{% enddocs %}

{% docs stg_deel_employment__employments__onboarding_due_date %}
Onboarding due date
{% enddocs %}

{% docs stg_deel_employment__employments__pto_accrual_start_date %}
Date when the number of vacation days the employee has left in the current year was last measured
{% enddocs %}

{% docs stg_deel_employment__employments__registered_by_icp_at %}
Date when ICP registered this employment on PRM software
{% enddocs %}

{% docs stg_deel_employment__employments__updated_at %}
Last timestamp the record was updated
{% enddocs %}

