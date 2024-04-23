#stg_deel_peo__peo_contracts

{% docs deel_peo_contracts__id %}
Table row identification value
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
The employee peoStartDate on PrismHR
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

#stg_deel_peo__peo_clients

{% docs deel_peo_clients__id %}
Timestamp when the contract was deactivated
{% enddocs %}

{% docs deel_peo_clients__deel_client_address_id %}
Deel address id to have the relation between the backend Deel address and the prisma hr client
{% enddocs %}

{% docs deel_peo_clients__prism_client_id %}
PrismHR generated client id, can be null if the PrismHR sync is not executed or failed
{% enddocs %}

{% docs deel_peo_clients__deel_entity_id %}
Deel Organization Entity id to represent the relation between the backend Deel Organization Entity and the PrismHR Client
{% enddocs %}

{% docs deel_peo_clients__primary_peo %}
Primary PEO for this client
{% enddocs %}

{% docs deel_peo_clients__status_code %}
Client current status
{% enddocs %}

{% docs deel_peo_clients__payroll_rep %}
Payroll representee for the client
{% enddocs %}

{% docs deel_peo_clients__service_type %}
Client service type
{% enddocs %}

{% docs deel_peo_clients__deliver_checks %}
The client delivery checks
{% enddocs %}

{% docs deel_peo_clients__corporation_type %}
The client corporation type
{% enddocs %}

{% docs deel_peo_clients__fed_id_number %}
The client fedId number
{% enddocs %}

{% docs deel_peo_clients__client_name %}
The client name on PrismHR
{% enddocs %}

{% docs deel_peo_clients__legal_name %}
The legal name on PrismHR
{% enddocs %}

{% docs deel_peo_clients__created_at %}
Date of the record creation
{% enddocs %}

{% docs deel_peo_clients__updated_at %}
Date of the record last update
{% enddocs %}

{% docs deel_peo_clients__prism_synced_at %}
Null if the record has been never created on PrismHR, if not it will show the last date and time in which the data was sync
{% enddocs %}

{% docs deel_peo_clients__status_updated_at %}
When the client status is going to be apply
{% enddocs %}

{% docs deel_peo_clients__activated_at %}
Timestamp when PEO client was activated
{% enddocs %}

{% docs deel_peo_clients__deactivated_at %}
Timestamp when PEO client was deactivated
{% enddocs %}

{% docs deel_peo_clients__is_active %}
Flag (T/F) indicating if PEO client is currently active
{% enddocs %}


#stg_deel_peo__peo_employee_profiles
{% docs deel_peo_employee_profiles__id %}
Table row identification value
{% enddocs %}

{% docs deel_peo_employee_profiles__deel_employee_profile_id %}
Deel backend profile id to which this row will be related
{% enddocs %}

{% docs deel_peo_employee_profiles__emergency_contact_phone %}
PEO employee emergency contact phone
{% enddocs %}

{% docs deel_peo_employee_profiles__emergency_contact_name %}
PEO employee emergency contact name
{% enddocs %}

{% docs deel_peo_employee_profiles__ethnicity %}
PEO employee optional identification value for ethnicity
{% enddocs %}

{% docs deel_peo_employee_profiles__disability %}
PEO employee optional identification value for disability
{% enddocs %}

{% docs deel_peo_employee_profiles__veteran_status %}
PEO employee union status
{% enddocs %}

{% docs deel_peo_employee_profiles__union_status %}
{% enddocs %}

{% docs deel_peo_employee_profiles__emergency_contact_relationship %}
PEO employee emergency contact relationship
{% enddocs %}

{% docs deel_peo_employee_profiles__emergency_contact_email %}
PEO employee emergency contact email
{% enddocs %}

{% docs deel_peo_employee_profiles__has_accepted_electronic_consent_fill %}
Flag to indicate if the employee accepted the electronic consent fill
{% enddocs %}

{% docs deel_peo_employee_profiles__is_waiting_for_ssn %}
Flag to indicate if the employee is waiting for an ssn number
{% enddocs %}

{% docs deel_peo_employee_profiles__created_at %}
Date of the record creation
{% enddocs %}

{% docs deel_peo_employee_profiles__updated_at %}
Date of the record last update
{% enddocs %}

{% docs deel_peo_employee_profiles__accepted_electronic_consent_fill_at %}
Timestamp in which the acceptedElectronicConsentFill was accepted or rejected
{% enddocs %}

{% docs deel_peo_employee_profiles__acknowledged_wse_notice_at %}
Timestamp in which the WSE notice was acknowledged
{% enddocs %}


#stg_deel_peo__peo_agreements
{% docs deel_peo_agreements__peo_agreement_id %}
Table row identification value
{% enddocs %}

{% docs deel_peo_agreements__peo_agreement_public_id %}
Record public unique id
{% enddocs %}

{% docs deel_peo_agreements__signature_id %}
Foreign key Signature id to which this row will be related
{% enddocs %}

{% docs deel_peo_agreements__file_submission_id %}
Foreign key Peo File Submissions id to which this row will be related
{% enddocs %}

{% docs deel_peo_agreements__employee_profile_id %}
Foreign key Peo Employee Profile to which this row belongs
{% enddocs %}

{% docs deel_peo_agreements__peo_agreement_type %}
Type of the agreement
{% enddocs %}

{% docs deel_peo_agreements__created_at %}
Date of the record creation
{% enddocs %}

{% docs deel_peo_agreements__updated_at %}
Date of the record last update
{% enddocs %}


#stg_deel_peo__peo_file_submissions
{% docs deel_peo_file_submissions__peo_file_submission_id %}
Table row identification value
{% enddocs %}

{% docs deel_peo_file_submissions__peo_file_submission_public_id %}
record public unique id
{% enddocs %}

{% docs deel_peo_file_submissions__peo_file_id %}
foreign key for the files
{% enddocs %}

{% docs deel_peo_file_submissions__deel_owner_profile_id %}
foreign key for the profile
{% enddocs %}

{% docs deel_peo_file_submissions__deel_reviewer_profile_id %}
foreign key for the profile of the user who has reviewed the files
{% enddocs %}

{% docs deel_peo_file_submissions__contract_requirement_id %}
foreign key if the submission is related to a contract requirement
{% enddocs %}

{% docs deel_peo_file_submissions__deel_contract_id %}
foreign key if the submission is related to a contract
{% enddocs %}

{% docs deel_peo_file_submissions__reviewer %}
User type who has to review the submission
{% enddocs %}

{% docs deel_peo_file_submissions__update_notes %}
Additional info for any update
{% enddocs %}

{% docs deel_peo_file_submissions__rejection_reason %}
reason for rejecting the file uploaded
{% enddocs %}

{% docs deel_peo_file_submissions__status %}
status of the submission
{% enddocs %}

{% docs deel_peo_file_submissions__created_at %}
Date of the record creation
{% enddocs %}

{% docs deel_peo_file_submissions__updated_at %}
Date of the record last update
{% enddocs %}

{% docs deel_peo_file_submissions__rejected_at %}
rejection date of this document
{% enddocs %}

{% docs deel_peo_file_submissions__approved_at %}
approval date of this document
{% enddocs %}

{% docs deel_peo_file_submissions__archived_at %}
when the submission was archived
{% enddocs %}


