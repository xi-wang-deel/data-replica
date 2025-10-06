# int_deel_employment_enriched

{% docs int_deel_employment_enriched__client_team_id %}
Reference to client team data
{% enddocs %}

{% docs int_deel_employment_enriched__contract_id %}
Reference to contract model
{% enddocs %}

{% docs int_deel_employment_enriched__contract_oid %}
Hashed ID for the contract, used on Deel Platform
{% enddocs %}

{% docs int_deel_employment_enriched__employee_id %}
Reference to employee model
{% enddocs %}

{% docs int_deel_employment_enriched__employment_id %}
Table PK
{% enddocs %}

{% docs int_deel_employment_enriched__eor_contract_id %}
Reference to eor contract model. It is different of contract ID in contract model
{% enddocs %}

{% docs int_deel_employment_enriched__icp_id %}
Reference to ICP data
{% enddocs %}

{% docs int_deel_employment_enriched__payroll_legal_entity_id %}
Reference to entity date
{% enddocs %}

{% docs int_deel_employment_enriched__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs int_deel_employment_enriched__employee_name %}
Employee full name
{% enddocs %}

{% docs int_deel_employment_enriched__employee_number %}
Optional identifier of the employee, commonly used in payroll softwares
{% enddocs %}

{% docs int_deel_employment_enriched__employment_country %}
Employment country
{% enddocs %}

{% docs int_deel_employment_enriched__employment_state %}
Employment state
{% enddocs %}

{% docs int_deel_employment_enriched__employment_status %}
Status of employment
{% enddocs %}

{% docs int_deel_employment_enriched__is_migrated_from_previous_payroll_provider %}
TRUE if the employment was migrated from payroll provider (ICP)
{% enddocs %}

{% docs int_deel_employment_enriched__is_registered_by_icp %}
Flag identifying if the employment was register by the corresponding ICP
{% enddocs %}

{% docs int_deel_employment_enriched__registration_lead_time %}
Country registration lead time
{% enddocs %}

{% docs int_deel_employment_enriched__deel_payroll_start_date %}
The Deel payroll start date is the day when Deel starts to manage the payroll for this employee
{% enddocs %}

{% docs int_deel_employment_enriched__first_cycle_end_date %}
End date of the employment's first payroll cycle
{% enddocs %}

{% docs int_deel_employment_enriched__first_cycle_start_date %}
Start date of the employment's first payroll cycle
{% enddocs %}

{% docs int_deel_employment_enriched__last_cycle_end_date %}
End date of the employment's last payroll cycle
{% enddocs %}

{% docs int_deel_employment_enriched__last_cycle_start_date %}
Start date of the employment's last payroll cycle
{% enddocs %}

{% docs int_deel_employment_enriched__leaver_cycle_end_date %}
End date of the employment's first payroll cycle with when the employee has the status of "leaver". The leaver cycle is not always the last cycle created for the employment
{% enddocs %}

{% docs int_deel_employment_enriched__leaver_cycle_start_date %}
Start date of the employment's first payroll cycle with when the employee has the status of "leaver". The leaver cycle is not always the last cycle created for the employment
{% enddocs %}

{% docs int_deel_employment_enriched__onboarding_due_date %}
Due date for employee`s onboarding
{% enddocs %}

{% docs int_deel_employment_enriched__registered_by_icp_date %}
Date of employee's registered in the ICP system. It can be used as a proxy for employee`s onboarding date
{% enddocs %}

{% docs int_deel_employment_enriched__starter_cycle_end_date %}
End date of the employment's first payroll cycle with when the employee has the status of "starter". The starter cycle is not always the first cycle created for the employment
{% enddocs %}

{% docs int_deel_employment_enriched__starter_cycle_start_date %}
Start date of the employment's first payroll cycle with when the employee has the status of "starter". The starter cycle is not always the first cycle created for the employment
{% enddocs %}

{% docs int_deel_employment_enriched__profile_id %}
Employment profile ID from data source employment.employees
{% enddocs %}

{% docs int_deel_employment_enriched__payroll_settings_id %}
The ACTIVE payroll settings for which the employment is tied to
{% enddocs %}

{% docs int_deel_employment_enriched__employment_payroll_settings_effective_date %}
Date past which the ACTIVE payroll settings association came into effect
{% enddocs %}

{% docs int_deel_employment_enriched__first_regular_cycle_start_date %}
The payroll cycle start date for the contract's first regular cycle
{% enddocs %}

{% docs int_deel_employment_enriched__payroll_organization_id %}
It is the organization of the entity running the payroll cycle
{% enddocs %}
