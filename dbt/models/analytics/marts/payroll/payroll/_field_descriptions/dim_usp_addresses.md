# dim_usp_addresses

{% docs dim_usp_addresses__contract_address_id %}
FK to int_contract_addresses
{% enddocs %}

{% docs dim_usp_addresses__contract_id %}
FK for contract models
{% enddocs %}

{% docs dim_usp_addresses__contract_oid %}
Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs dim_usp_addresses__employee_address_id %}
FK for legal_entity.employee_addresses
{% enddocs %}

{% docs dim_usp_addresses__employee_id %}
FK for employee models
{% enddocs %}

{% docs dim_usp_addresses__employment_id %}
Reference to employment.employments table
{% enddocs %}

{% docs dim_usp_addresses__payroll_legal_entity_id %}
Unique ID of the legal entity handling the payroll for this contract
{% enddocs %}

{% docs dim_usp_addresses__contract_city %}
The city of the contract address
{% enddocs %}

{% docs dim_usp_addresses__contract_country %}
The country of the contract address
{% enddocs %}

{% docs dim_usp_addresses__contract_state %}
The state of the contract address
{% enddocs %}

{% docs dim_usp_addresses__contract_street %}
The street of the contract address
{% enddocs %}

{% docs dim_usp_addresses__contract_zip %}
The postal code of the contract address
{% enddocs %}

{% docs dim_usp_addresses__employee_home_city %}
The city of the employee home address
{% enddocs %}

{% docs dim_usp_addresses__employee_home_country %}
The country of the employee home address
{% enddocs %}

{% docs dim_usp_addresses__employee_home_state %}
The state of the employee home address
{% enddocs %}

{% docs dim_usp_addresses__employee_home_street %}
The street of the employee home address
{% enddocs %}

{% docs dim_usp_addresses__employee_home_zip %}
The postal code of the employee home address
{% enddocs %}

{% docs dim_usp_addresses__employee_local_jurisdiction %}
the city/district level tax jurisdiction of the employee
{% enddocs %}

{% docs dim_usp_addresses__employee_state_jurisdiction %}
the state/province level tax jurisdiction of the location of the employee
{% enddocs %}

{% docs dim_usp_addresses__employee_work_city %}
The city of the employee work address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_country %}
The country of the employee work address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_location_physical_city %}
The city of the employee work physical location address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_location_physical_country %}
The country of the employee work physical location address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_location_physical_state %}
The state of the employee work physical location address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_location_physical_street %}
The street of the employee work physical location address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_location_physical_zip %}
The postal code of the employee work physical location address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_state %}
The state of the employee work address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_street %}
The street of the employee work address
{% enddocs %}

{% docs dim_usp_addresses__employee_work_zip %}
The postal code of the employee work address
{% enddocs %}

{% docs dim_usp_addresses__full_contract_address %}
Full contract address
{% enddocs %}

{% docs dim_usp_addresses__full_employee_home_address %}
Full employee home address
{% enddocs %}

{% docs dim_usp_addresses__full_employee_work_address %}
Full employee work address
{% enddocs %}

{% docs dim_usp_addresses__full_employee_work_location_physical_address %}
Full employee work physical location address
{% enddocs %}

{% docs dim_usp_addresses__is_employee_address_active %}
TRUE for active employee address
{% enddocs %}

{% docs dim_usp_addresses__is_employee_address_pending %}
EmployeeAddress is pending while we are confirming the associated taxes with this combination of work location and home address. 
So only non pending EmployeeAddresses have EmployeeAddressSubjectedTaxes.
{% enddocs %}

{% docs dim_usp_addresses__is_wfh %}
Boolean indicating Work-from-home location
{% enddocs %}

{% docs dim_usp_addresses__unique_key %}
Table PK
{% enddocs %}

{% docs dim_usp_addresses__contract_address_created_at %}
Timestamp of when the contract address record was created
{% enddocs %}

{% docs dim_usp_addresses__contract_address_updated_at %}
Last update time of the contract address record
{% enddocs %}

{% docs dim_usp_addresses__employee_address_created_at %}
Timestamp of when the employee address record was created
{% enddocs %}

{% docs dim_usp_addresses__employee_address_end_date %}
Date when work location or home address changed, or employee is terminated. If null, then employeeAddress is active.
{% enddocs %}

{% docs dim_usp_addresses__employee_address_start_date %}
Date when work location or home address changed, or employee is hired
{% enddocs %}

{% docs dim_usp_addresses__employee_address_updated_at %}
Last update time of the employee address record
{% enddocs %}

