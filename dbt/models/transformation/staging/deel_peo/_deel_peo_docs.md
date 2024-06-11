#stg_deel_peo__peo_contracts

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

{% docs deel_peo_contracts__prism_active_date %}
Date when the employee was synced with prism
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

{% docs deel_peo_clients__peo_client_id %}
ID of the PEO Client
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

# stg_deel_peo__peo_benefit_groups

{% docs stg_deel_peo__peo_benefit_groups__peo_benefit_group_id %}
Unique identifier of PEO Benefit Group
{% enddocs %}

{% docs stg_deel_peo__peo_benefit_groups__peo_client_id %}
Client id to which this benefit group belongs
{% enddocs %}

{% docs stg_deel_peo__peo_benefit_groups__prism_group_id %}
The group Id on PrismHR
{% enddocs %}

{% docs stg_deel_peo__peo_benefit_groups__name %}
The group name on PrismHR
{% enddocs %}

{% docs stg_deel_peo__peo_benefit_groups__created_at %}
When benefit group was created
{% enddocs %}

{% docs stg_deel_peo__peo_benefit_groups__updated_at %}
When benefit group was last updated
{% enddocs %}

# stg_deel_peo__peo_organization_applications

{% docs stg_deel_peo__peo_organization_applications__legal_entity_public_id %}
Legal Entity Public Id. Can be joined to Legal Entities table.
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__organization_id %}
Organization id to have the relation between the backend Deel organization and the prisma application
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__peo_organization_application_id %}
Unique identifier for PEO Organization Application
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__is_new_entity_creation_required %}
Needs a new entity creation
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__has_epli_insurance %}
Has EPLI Insurance (Employment Practices Liability Insurance)
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__services %}
PEO services
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__status %}
Client Application status
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__peo_start_date %}
Date of the PEO start
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__created_at %}
Timestamp when PEO Organization Application was created
{% enddocs %}

{% docs stg_deel_peo__peo_organization_applications__updated_at %}
Timestamp when PEO Organization Application was last updated
{% enddocs %}

# stg_deel_peo__peo_employee_terminations

{% docs stg_deel_peo__peo_employee_terminations__peo_contract_id %}
Foreign key related to a peo contract
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__peo_employee_termination_id %}
Unique identifier for PEO Employee Termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__public_id %}
Record public unique id
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__termination_impact_id %}
The termination impact of this termination. Can be joined to termination_impacts table.
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__eligible_for_rehire %}
The flag to indicate if the employee is eligible for rehire
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__eligible_for_rehire_reason %}
The reason why the option eligible for rehire was selected
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__has_informed_employee %}
Flag indicating if employee has been informed of termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__is_sensitive %}
Flag indiciating if termination contains sensitive details
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__reason %}
Reason of the employee termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__status %}
Status of the termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__type %}
Type of the termination
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__desired_contract_end_date %}
Date of the desire end contract
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__created_at %}
Timestamp when PEO Termination was created
{% enddocs %}

{% docs stg_deel_peo__peo_employee_terminations__updated_at %}
Timestamp when PEO Termination was updated
{% enddocs %}

# stg_deel_peo__prism_resource_requests

{% docs stg_deel_peo__prism_resource_requests__external_entity_id %}
Deel’s Legal Entity public id that this prism field request belongs
{% enddocs %}

{% docs stg_deel_peo__prism_resource_requests__prism_resource_request_id %}
Unique identifier of Prism Resource Request
{% enddocs %}

{% docs stg_deel_peo__prism_resource_requests__public_id %}
Unique public identifier for the record
{% enddocs %}

{% docs stg_deel_peo__prism_resource_requests__description %}	
Description from the resource
{% enddocs %}

{% docs stg_deel_peo__prism_resource_requests__resource %}
Resource that request from prism
{% enddocs %}

{% docs stg_deel_peo__prism_resource_requests__status %}
The status for the request
{% enddocs %}

# stg_deel_peo__peo_files
{% docs stg_deel_peo__peo_files__peo_file_id %}
Table row identification value
{% enddocs %}

{% docs stg_deel_peo__peo_files__public_id %}
record public unique id
{% enddocs %}

{% docs stg_deel_peo__peo_files__deel_profile_id %}
Deel backend profile id to which this row will be related
{% enddocs %}

{% docs stg_deel_peo__peo_files__persisted_path_pattern %}
Path pattern to use to store/retrieve the file on the S3 service
{% enddocs %}

{% docs stg_deel_peo__peo_files__created_at %}
Date of the record creation
{% enddocs %}

{% docs stg_deel_peo__peo_files__updated_at %}
Date of the record last update
{% enddocs %}

{% docs stg_deel_peo__peo_files__filenames %}
Filenames to use - structure: Array<{ uid?: String, filename: String }>
{% enddocs %}

# stg_deel_peo__peo_general_employer_questionnaires
{% docs stg_deel_peo__peo_general_employer_questionnaires__peo_general_employer_questionnaires_id %}
Table row identification value
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__public_id %}
record public unique id
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__external_entity_id %}
External legal entity id to have the relation between the public table legal entity
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__signature_id %}
Foreign key Signature id to which this row will be related
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__benefit_submission_file_id %}
The file id of the benefits submission file
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__job_title %}
Job title
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__census_entry %}
Indicate if  census entry is manual or via file
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__had_some_health_serious_last_5_years %}
Had some heath serious in last 5 years
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__have_anyone_passing_some_health_plan_care %}
Have anyone passing for some health plan care
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__have_anyone_some_advised_medical_care %}
Have anyone some advised medical care
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__have_anyone_pregnant %}
Have anyone pregnant
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__have_over_100_lives_benefit %}
Have over 100 lives in benefit
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__created_at %}
Date of the record creation
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__updated_at %}
Date of the record last update
{% enddocs %}

{% docs stg_deel_peo__peo_general_employer_questionnaires__illness %}
Illness: Array<string>
{% enddocs %}

# stg_deel_peo__peo_ghq_files
{% docs stg_deel_peo__peo_ghq_files__peo_ghq_file_id %}
Table row identification value
{% enddocs %}

{% docs stg_deel_peo__peo_ghq_files__public_id %}
record public unique id
{% enddocs %}

{% docs stg_deel_peo__peo_ghq_files__general_employer_questionnaire_id %}
Foreign key General Employer Questionnaire id to which this row will be related
{% enddocs %}

{% docs stg_deel_peo__peo_ghq_files__peo_file_id %}
Foreign key Peo File id to which this row will be related
{% enddocs %}

{% docs stg_deel_peo__peo_ghq_files__created_at %}
Date of the record creation
{% enddocs %}

{% docs stg_deel_peo__peo_ghq_files__updated_at %}
Date of the record last update
{% enddocs %}

# stg_deel_peo__peo_prospects
{% docs stg_deel_peo__peo_prospects__peo_prospect_id %}
Table row identification value
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__public_id %}
record public unique id
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__deel_profile_id %}
Deel backend profile id to which this row will be related
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__organization_id %}
Prospect organization id
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__organization_name %}
Prospect organization name
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__contact_name %}
Prospect contact name
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__contact_email %}
Prospect contact email
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__owned_by_peo_specialist %}
Flag to indicate if the PEO specialist have ownership of the prospect onboarding
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__created_at %}
Date of the record creation
{% enddocs %}

{% docs stg_deel_peo__peo_prospects__updated_at %}
Date of the record last update
{% enddocs %}

# stg_deel_peo__peo_risk_underwritings
{% docs stg_deel_peo__peo_risk_underwritings__peo_risk_underwriting_id %}
Table row identification value
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__public_id %}
Unique public identifier for the record
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__external_entity_id %}
Deel's Legal Entity public id that this risk underwritting belongs
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__signature_id %}
Foreign key Signature to which this row will be related
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__submission_file_id %}
File id of the risk underwriting submission, containing all filled data in a pdf format
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__company_details %}
detailed narrative of company and/or employee operations
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__payroll_provider %}
current company payroll provider
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__employee_equipments_details %}
details of the equipments that employee use
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__crunchbase_link %}
crunchbase link
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__pay_frequency %}
pay frequency
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__in_business_since %}
In business Since
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__naics_code %}
NAICs Code
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__has_other_entity_use_this_ein %}
Any other entities use this EIN?
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__handle_diverse_equipments %}
Do your employees handle diverse products, prototypes, machinery, and tools?
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__has_exclusion_from_work_compensation_coverage %}
Any owners previously excluded from Worker Compensation coverage?
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__created_at %}
Date of the record creation
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__updated_at %}
Date of the record last update
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__operation_start_time %}
operation start time
{% enddocs %}

{% docs stg_deel_peo__peo_risk_underwritings__operation_end_time %}
operation end time
{% enddocs %}

# stg_deel_peo__peo_user_events

{% docs stg_deel_peo__peo_user_events__deel_contract_id %}
The related contract id in which originated the changes for this event if applicable
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__deel_profile_id %}
Deel backend profile id to which this row will be related
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__peo_user_event_id %}
Unique identifier of the PEO User Event
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__public_id %}	
Record public unique id
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__resource_id %}
The resource id related to the event if applicable
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__description %}
Description of the event
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__event_type %}
The type of the event
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__user_type %}
The user type that triggered the event
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__created_at %}
Date of the record creation
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__event_date %}
Date of the record last update
{% enddocs %}

{% docs stg_deel_peo__peo_user_events__updated_at %}
Date when the event happened
{% enddocs %}