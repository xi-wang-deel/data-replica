 # int_ba_benefits

{% docs int_ba_benefits__ba_contract_benefit_id %}
"Unique ID of the ContractBenefit."
{% enddocs %}

{% docs int_ba_benefits__client_selected_plan_id %}
"Plan ID selected by a client."
{% enddocs %}

{% docs int_ba_benefits__client_selected_provider_id %}
"Provider ID selected by a client."
{% enddocs %}

{% docs int_ba_benefits__contract_id %}
"Numerical contract ID from Deel platform"
{% enddocs %}

{% docs int_ba_benefits__employee_selected_plan_id %}
"Plan ID selected by an employee. If selected this is the one that actually is in force."
{% enddocs %}

{% docs int_ba_benefits__employee_selected_provider_id %}
"Provider ID selected by an employee. If selected this is the one that actually is in force."
{% enddocs %}

{% docs int_ba_benefits__offered_through_oe_id %}
"The open enrollment through which the benefit was offered."
{% enddocs %}

{% docs int_ba_benefits__offered_through_qle_id %}
"The qualifying life event through which the benefit was offered."
{% enddocs %}

{% docs int_ba_benefits__benefit_class %}
"Concatenated value: Client company name - client selected plan name"
{% enddocs %}

{% docs int_ba_benefits__benefit_type %}
"The type of benefit the provider offers"
{% enddocs %}

{% docs int_ba_benefits__client_contribution_type %}
"This is the type the client contribution limits are based on"
{% enddocs %}

{% docs int_ba_benefits__client_contribution_value %}
"This is the value the client is expected to contribute to the Employee Benefit"
{% enddocs %}

{% docs int_ba_benefits__client_dependent_contribution_type %}
""
{% enddocs %}

{% docs int_ba_benefits__client_dependent_contribution_value %}
""
{% enddocs %}

{% docs int_ba_benefits__client_employee_contribution_type %}
""
{% enddocs %}

{% docs int_ba_benefits__client_employee_contribution_value %}
""
{% enddocs %}

{% docs int_ba_benefits__client_max_contribution %}
"Maximum amount the client is willing to contribute to the employee’s benefit"
{% enddocs %}

{% docs int_ba_benefits__client_min_contribution %}
"Minimum amount the client is willing to contribute to the employee’s benefit"
{% enddocs %}

{% docs int_ba_benefits__client_period_contribution %}
"Client period contribution in local currency. Corresponds to Standard Employer's Monthly Contribution in Deel Admin."
{% enddocs %}

{% docs int_ba_benefits__client_selected_plan_description %}
"Description of a plan selected by client"
{% enddocs %}

{% docs int_ba_benefits__client_selected_plan_name %}
"Client selected plan name"
{% enddocs %}

{% docs int_ba_benefits__client_selected_plan_policy_number %}
"Client selected plan policy number"
{% enddocs %}

{% docs int_ba_benefits__client_selected_plan_price_period %}
"Client selected plan price period"
{% enddocs %}

{% docs int_ba_benefits__client_selected_provider_billing_period_rule %}
"Client selected provider billing period rule"
{% enddocs %}

{% docs int_ba_benefits__client_selected_provider_currency %}
"Plan cost currency configured for a provider selected by client."
{% enddocs %}

{% docs int_ba_benefits__client_selected_provider_eligibility_rule %}
"Client selected provider eligibility rule"
{% enddocs %}

{% docs int_ba_benefits__client_selected_provider_eligibility_value %}
"Client selected provider eligibility value"
{% enddocs %}

{% docs int_ba_benefits__client_selected_provider_name %}
"Client selected provider name"
{% enddocs %}

{% docs int_ba_benefits__client_total_contribution %}
"This is the total value the client committed to pay for the employee benefit in local currency. This total is the result of adding all client periodical contributions over the contract_benefit duration. Corresponds to Current cycle employer’s contribution in Deel Admin."
{% enddocs %}

{% docs int_ba_benefits__confirmed_end_date_dd_mm_yyyy %}
"Actual contract start date in dd_mm_yyyy format"
{% enddocs %}

{% docs int_ba_benefits__contract_type %}
"Type of contract (payg tasks, time based, etc.)"
{% enddocs %}

{% docs int_ba_benefits__contribution_period %}
"Contribution period"
{% enddocs %}

{% docs int_ba_benefits__cover_all %}
"Flag indicating if benefit will fully cover the employee"
{% enddocs %}

{% docs int_ba_benefits__cover_dependents %}
"Flag indicating if benefit will cover dependents"
{% enddocs %}

{% docs int_ba_benefits__coverage_group %}
"The coverage group of the benefit provider plan contribution rule. This is the group of people that are covered by the benefit, and the group that the contribution rule applies to."
{% enddocs %}

{% docs int_ba_benefits__dependents_coverage_cost %}
"Cost of dependents coverage in local currency"
{% enddocs %}

{% docs int_ba_benefits__does_allow_dependents %}
"True if plan allows to add dependents"
{% enddocs %}

{% docs int_ba_benefits__employee_age %}
"Age of the employee"
{% enddocs %}

{% docs int_ba_benefits__employee_contribution_type %}
"The value type of the contribution the client pays for the employee benefit cost. Can be fixed or percentage."
{% enddocs %}

{% docs int_ba_benefits__employee_contribution_value %}
"The value of the contribution the client pays for the employee."
{% enddocs %}

{% docs int_ba_benefits__employee_coverage_cost %}
"Coverage cost of the employee in local currency"
{% enddocs %}

{% docs int_ba_benefits__employee_gender %}
"Gender of an employee"
{% enddocs %}

{% docs int_ba_benefits__employee_max_contribution %}
"Maximum amount in local currency the employee is allowed to contribute to their benefit"
{% enddocs %}

{% docs int_ba_benefits__employee_min_contribution %}
"Minimum amount in local currency the employee is requested to contribute to their benefit"
{% enddocs %}

{% docs int_ba_benefits__employee_period_contribution %}
Employee period contribution in local currency. Corresponds to Standard Monthly Cost of Plan in Deel Admin.

Note that this column has a known issue where much of the time, it actually corresponds to the TOTAL added contribution by the employee plus the client.
These cases are best evaluated on a case-by-case basis.
{% enddocs %}

{% docs int_ba_benefits__employee_selected_benefit_type %}
"Benefit type selected by an employee"
{% enddocs %}

{% docs int_ba_benefits__employee_selected_plan_description %}
"Description of a plan selected by an employee"
{% enddocs %}

{% docs int_ba_benefits__employee_selected_plan_name %}
"Plan name selected by an employee"
{% enddocs %}

{% docs int_ba_benefits__employee_selected_plan_policy_number %}
"Plan policy number selected by an employee"
{% enddocs %}

{% docs int_ba_benefits__employee_selected_provider_currency %}
"Plan cost currency configured for a provider selected by an employee."
{% enddocs %}

{% docs int_ba_benefits__employee_selected_provider_name %}
"Provider name selected by an employee"
{% enddocs %}

{% docs int_ba_benefits__employee_total_contribution %}
This is the annual value the employee committed to pay for the benefit. 
This total is the result of adding all employee periodical contributions over a full year duration. 
Corresponds to Current Cycle Cost of Plan in Deel Admin.

Note that this column has a known issue where much of the time, it actually corresponds to the TOTAL added contribution by the employee plus the client.
These cases are best evaluated on a case-by-case basis.
{% enddocs %}

{% docs int_ba_benefits__has_admin_benefit_change %}
"Flag (T/F) - indicates if the benefits record was altered."
{% enddocs %}

{% docs int_ba_benefits__has_employee_disability %}
"Flag (T/F) - indicates if an employee has disability"
{% enddocs %}

{% docs int_ba_benefits__is_employee_tobacco_user %}
"Flag (T/F) - indicates if an employee is an tobacco user"
{% enddocs %}

{% docs int_ba_benefits__is_hsa_compatible %}
"Whether the plan is HSA compatible or not. This means that an employee enrolled into this plan is eligible to open an Health Savings Account (if their employer offers one)"
{% enddocs %}

{% docs int_ba_benefits__is_insurer_list_3_months %}
"Flag (T/F) - indicates if an employee benefits is currently active or was active in the last 3 months."
{% enddocs %}

{% docs int_ba_benefits__is_insurer_list %}
"Flag (T/F) - indicates if an employee benefits is currently active."
{% enddocs %}

{% docs int_ba_benefits__provider_country %}
"Country of the provider selected by client."
{% enddocs %}

{% docs int_ba_benefits__provider_custom_status %}
"Provider custom status: Active, Terminated, Inactive"
{% enddocs %}

{% docs int_ba_benefits__rejection_reason %}
"The reason why the benefit was rejected."
{% enddocs %}

{% docs int_ba_benefits__status %}
Status of the benefit. 
{% enddocs %}

{% docs int_ba_benefits__total_period_contribution %}
Client period contribution + employee period contribution in local currency.

Note that employee contribution columns have a known case wherein sometimes, they correspond to the TOTAL contribution of the employee plus client.
Therefore, this column may sometimes double-count client contributions.
These are best evaluated on a case-by-case basis.
{% enddocs %}

{% docs int_ba_benefits__benefit_enrollment_window_ends_at %}
"The time the benefit is no longer available to enroll or make changes in."
{% enddocs %}

{% docs int_ba_benefits__benefit_enrollment_window_starts_at %}
"The time the benefit becomes available to enroll in."
{% enddocs %}

{% docs int_ba_benefits__billing_ended_at %}
"The time when the employee benefit billing ended."
{% enddocs %}

{% docs int_ba_benefits__coverage_start_at %}
"The time when the employee benefit coverage started."
{% enddocs %}

{% docs int_ba_benefits__created_at %}
"Timestamp of creation"
{% enddocs %}

{% docs int_ba_benefits__deleted_at %}
Timestamp when record was deleted.
This is only valid for records before January 20, 2025 (the date of the bitemporal refactor). 
Nonetheless, the field is kept here as it may contain useful information.
{% enddocs %}

{% docs int_ba_benefits__offering_ended_or_contract_terminated_at %}
End date of the client offering of the benefit. 
This has a value when the client stops offering the benefit or the contract ends.
This does NOT have a value when the employee opted out, but the benefit is still being offered by the client.
The field was configured as such because this is what is needed by providers in reports we send to them.
{% enddocs %}

{% docs int_ba_benefits__ended_or_opted_out_at %}
End date of the benefit, including when the employee opted out of the benefit.
This has a value when the client stops offering the benefit, the contract ends, or the employee opts out.
{% enddocs %}

{% docs int_ba_benefits__ended_at %}
Timestamp when the employee opted-out of the benefit.
Specifically, this is the date of the ingest that configured the employee as opted-out on the Deel platform. 
It may be later than the actual opt-out date seen from the provider's / broker's side.
{% enddocs %}

{% docs int_ba_benefits__estimated_opted_out_at %}
Last day of the previous month from opt-out date.
Since there may be a delay between the real-life opted-out date and the ingest date (given by opted_out_at),
this is our best guess at estimating the real-opted out date without crossing-over to the next month.
{% enddocs %}

{% docs int_ba_benefits__first_billing_at %}
"The time when the employee benefit billing will first commence."
{% enddocs %}

{% docs int_ba_benefits__is_admin_benefit_change_pre_contract_start_date %}
"Flag (T/F) - indicates if a benefit record was altered before contract start date."
{% enddocs %}

{% docs int_ba_benefits__offered_or_contract_started_at %}
Latest date between the benefit offering date and the contract start date.
{% enddocs %}

{% docs int_ba_benefits__updated_at %}
"Timestamp when record was last updated."
{% enddocs %}

{% docs int_ba_benefits__total_annual_contribution %}
"Total annual contribution calculated as employee total contribution + client total contribution."

Note that employee contribution columns have a known case wherein sometimes, they correspond to the TOTAL contribution of the employee plus client.
Therefore, this column may sometimes double-count client contributions.
These are best evaluated on a case-by-case basis.
{% enddocs %}

{% docs int_ba_benefits__is_ben_admin %}
Flag indicating if benefit is handled through Benefits Admin
{% enddocs %}

{% docs int_ba_benefits__eligibility_start_date %}
Start date of Benefit eligibility. Refers to the first day of the month following the contract's start date.
If the contract's start date is already the first day of the month, then refers to that start date instead.
{% enddocs %}

{% docs int_ba_benefits__eligibility_end_date %}
End date of Benefit eligibility. Refers to the last day of the month of the contract's end date.
{% enddocs %}

{% docs int_ba_benefits__is_benefit_mandatory %}
Flag indicating if benefit is mandatory. 
Based on: Provider legal entity, whether or not the contract is part-time, and contract's work hours per week.
{% enddocs %}

{% docs int_ba_benefits__enrollment_id %}
Proxy surrogate key used to distinguish unique benefit enrollments. 
This is created using a combo of contract_id, benefit_id, and offered_at
{% enddocs %}

{% docs int_ba_benefits__enrolled_at %}
Estimate of when the contract enrolled to the benefit. 
For GP contracts enrolled after October 2025, this is accurate to the actual enrollment date.
For all other cases, this is obtained by getting the first historical timestamp when the benefit had status = 'ENROLLED'.
In either case, this is a generally reliable timestamp.
{% enddocs %}

{% docs int_ba_benefits__is_benefit_exception %}
Indicates if the benefit was offered by an org with discrimination on, i.e. an org that is not required to offer the 
same benefit to all employees.
{% enddocs %}

{% docs int_ba_benefits__is_client_selected_provider_administered_by_deel %}
Flag indicating if client-selected provider is administered by Deel in BenAdmin.
{% enddocs %}

{% docs int_ba_benefits__is_employee_selected_provider_administered_by_deel %}
Flag indicating if employee-selected provider is administered by Deel in BenAdmin.
{% enddocs %}

{% docs int_ba_benefits__eor_termination_completed_at %}
Timestamp when the EOR termination was completed in admin, which corresponds to the completion timestamp of the Deposit Refund step
{% enddocs %}