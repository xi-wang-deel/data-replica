# dim_payroll_employments

{% docs dim_payroll_employments__client_team_id %}
Reference to client team data
{% enddocs %}

{% docs dim_payroll_employments__contract_oid %}
Contract OID
{% enddocs %}

{% docs dim_payroll_employments__employment_id %}
Table PK
{% enddocs %}

{% docs dim_payroll_employments__contract_id %}
Contract ID
{% enddocs %}

{% docs dim_payroll_employments__organization_id %}
Related id to organization table
{% enddocs %}

{% docs dim_payroll_employments__payroll_legal_entity_id %}
Unique ID of the legal entity handling the payroll for this contract. 
For GP contracts, this is the client_legal_entity_id. 
For EOR contracts, this is the eor_legal_entity_id.
{% enddocs %}

{% docs dim_payroll_employments__contract_status %}
Status of the contract
{% enddocs %}

{% docs dim_payroll_employments__contract_type %}
Type of contract (payg tasks, time based, etc.)
{% enddocs %}

{% docs dim_payroll_employments__country %}
The country of the contract OID
{% enddocs %}

{% docs dim_payroll_employments__eor_pay_day %}
Date when the EOR contract is get paid
{% enddocs %}

{% docs dim_payroll_employments__is_active_now %}
Boolean showing whether the contract is currently active or not
{% enddocs %}

{% docs dim_payroll_employments__is_migrated_from_previous_payroll_provider %}
TRUE if the employment was migrated from payroll provider (ICP)
{% enddocs %}

{% docs dim_payroll_employments__is_onboarding_integrated_api %}
TRUE if the contract was integrated to a payroll software
{% enddocs %}

{% docs dim_payroll_employments__is_registered_by_icp %}
Flag identifying if the employment was register by the corresponding ICP
{% enddocs %}

{% docs dim_payroll_employments__vendor %}
Vendor software where the contract was synced
{% enddocs %}

{% docs dim_payroll_employments__eor_expected_pay_date %}
Expected pay date for eor entity. We take the min() end date from raw here in case there are multiple records
{% enddocs %}

{% docs dim_payroll_employments__first_cycle_start_date %}
Start date of the employment's first payroll cycle
{% enddocs %}

{% docs dim_payroll_employments__last_cycle_start_date %}
Start date of the employment's last payroll cycle
{% enddocs %}

{% docs dim_payroll_employments__last_payment_at %}
Last payment date for the contract
{% enddocs %}

{% docs dim_payroll_employments__leaver_cycle_start_date %}
Start date of the employment's first payroll cycle with when the employee has the status of leaver. The leaver cycle is not always the last cycle created for the employment
{% enddocs %}

{% docs dim_payroll_employments__registered_by_icp_date %}
Date of employee's registered in the ICP system. It can be used as a proxy for employee`s onboarding date
{% enddocs %}

{% docs dim_payroll_employments__starter_cycle_start_date %}
Start date of the employment's first payroll cycle with when the employee has the status of starter. The starter cycle is not always the first cycle created for the employment
{% enddocs %}

{% docs dim_payroll_employments__synced_date %}
The creation date of register in synced entities database and the registered by ICP date when the synced entity record is missing.
Synced date identifies the date when the contract was synced in the vendor software
{% enddocs %}
