# stg_deel_peo__peo_contracts

{% docs deel_peo_contracts__id %}
Technical unique identifier of PEO Contract. Cannot be joined with Deel contracts data; use deel_contract_id for this.
{% enddocs %}

{% docs deel_peo_contracts__deel_contract_id %}
Deel contract id to have the relation between the backend Deel contract
{% enddocs %}

{% docs deel_peo_contracts__deel_address_id %}
Deel address id to have the relation between the backend Deel Addresses
{% enddocs %}

{% docs deel_peo_contracts__deel_contract_oid %}
Deel contract oid to map employeeNumber on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__prism_client_id %}
PrismHR client id
{% enddocs %}

{% docs deel_peo_contracts__prism_employee_id %}
PrismHR generated employee id
{% enddocs %}

{% docs deel_peo_contracts__i9_alien_registration_number %}
Alien registration number or Uscis number if the employee is not an US citizen
{% enddocs %}

{% docs deel_peo_contracts__i94_admission_number %}
I94 admission number for employees with work authorization
{% enddocs %}

{% docs deel_peo_contracts__i9_foreign_passport_number %}
I9 passport number for employees with work authorization
{% enddocs %}

{% docs deel_peo_contracts__i9_passport_issuing_country %}
I9 passport country of issuance for employees with work authorization
{% enddocs %}

{% docs deel_peo_contracts__citizen_status %}
The employee citizenStatus on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__fed_file_status %}
The employee fedFileStatus on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__state_code %}
The employee state code on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__employee_status_code %}
The employeeStatusCode on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__employee_type_code %}
The employeeTypeCode on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__benefits_group %}
The employee benefitsGroup on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__pay_rate %}
The employee pay rate on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__pay_period %}
The employee payPeriod on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__pay_method %}
The employee payMethod on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__work_state_file_status %}
Filing status for the work state
{% enddocs %}

{% docs deel_peo_contracts__home_state_file_status %}
Filing status for the work state
{% enddocs %}

{% docs deel_peo_contracts__peo_contract_status %}
The status of the contract related integration on Prism
{% enddocs %}

{% docs deel_peo_contracts__job_code %}
The employee jobCode on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__gender %}
The employee gender on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__marital_status %}
The employee maritalStatus on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__work_location_code %}
The employee workLocationCode on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__zip_code %}
The employee zip code on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__ssn %}
The employee ssn on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__first_name %}
The employee firstName on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__last_name %}
The employee lastName on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__address %}
The employee addressLine1 on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__city %}
The employee city on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__pay_group %}
The employee payGroup on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__birth_date %}
The employee birthDate on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__created_at %}
Date of the record creation
{% enddocs %}

{% docs deel_peo_contracts__updated_at %}
Date of the record last update
{% enddocs %}

{% docs deel_peo_contracts__peo_start_date %}
The employee peoStartDate on PrismHR. 
This is when the employee started on Deel PEO, which may differ from their actual start date with the client.
{% enddocs %}

{% docs deel_peo_contracts__orig_hire_date %}
The employee origHireDate on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__last_hire_date %}
The employee lastHireDate on PrismHR
{% enddocs %}

{% docs deel_peo_contracts__i9_alien_registration_expiration_date %}
Alien registration expiration in format (YYYY-MM-DD format) for employees with work authorization
{% enddocs %}

{% docs deel_peo_contracts__activated_at %}
Timestamp when the contract was activated
{% enddocs %}

{% docs deel_peo_contracts__deactivated_at %}
Timestamp when the contract was deactivated
{% enddocs %}

{% docs deel_peo_contracts__is_active %}
Flag (T/F) indicating if contract is currently active - either before or after start date. 
{% enddocs %}

{% docs deel_peo_contracts__previous_address %}
Previous address of contract
{% enddocs %}

{% docs deel_peo_contracts__address_updated_at %}
Timestamp when address was updated to its current value
{% enddocs %}

{% docs deel_peo_contracts__prism_active_date %}
Date when the employee was synced with prism
{% enddocs %}

{% docs deel_peo_contracts__is_rehire %}
Flag (T/F) indicating if contract was created through the rehire flow
{% enddocs %}
