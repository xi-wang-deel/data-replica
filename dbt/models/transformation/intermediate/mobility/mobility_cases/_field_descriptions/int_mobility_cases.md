# int_mobility_cases

# int_mobility_cases

{% docs int_mobility_cases__applicant_hris_profile_id %}
unique id for the applicant HRIS profile
{% enddocs %}

{% docs int_mobility_cases__applicant_id %}
Visa applicant id
{% enddocs %}

{% docs int_mobility_cases__applicant_profile_id %}
unique id for the applicant profile
{% enddocs %}

{% docs int_mobility_cases__case_id %}
Unique ID for the record
{% enddocs %}

{% docs int_mobility_cases__contract_id %}
Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs int_mobility_cases__contract_oid %}
Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs int_mobility_cases__created_by_id %}
unique id of the person who created the update
{% enddocs %}

{% docs int_mobility_cases__current_process_assignee_id %}
unique id for the immigration agent assigned to the current process
{% enddocs %}

{% docs int_mobility_cases__current_process_id %}
current process that is being processed for the case
{% enddocs %}

{% docs int_mobility_cases__document_type_id %}
ID of the document type associated with the process
{% enddocs %}

{% docs int_mobility_cases__draft_contract_oid %}
unique id for the case contract
{% enddocs %}

{% docs int_mobility_cases__group_id %}
unique id for the group of linked cases for this case
{% enddocs %}

{% docs int_mobility_cases__new_case_id %}
Unique id for the case created for replacement
{% enddocs %}

{% docs int_mobility_cases__old_process_id %}
unique id for the legacy process
{% enddocs %}

{% docs int_mobility_cases__organization_id %}
Related id to the organization table. Unique identifier of an organization.
{% enddocs %}

{% docs int_mobility_cases__previous_completed_case_id %}
Unique id for the case that was completed before this one for the same organization
{% enddocs %}

{% docs int_mobility_cases__updated_by_id %}
profile id of the person who updated the case
{% enddocs %}

{% docs int_mobility_cases__applicant_email %}
email of the case applicant
{% enddocs %}

{% docs int_mobility_cases__applicant_name %}
"The name of the immigration applicant"
{% enddocs %}

{% docs int_mobility_cases__applicant_type %}
profile type of the applicant
{% enddocs %}

{% docs int_mobility_cases__case_migration_status %}
dimension to check if the case was migrated/deleted or if it is legit
{% enddocs %}

{% docs int_mobility_cases__case_purposes %}
array with all the process purposes for the case
{% enddocs %}

{% docs int_mobility_cases__case_type_name %}
Name of the case type
{% enddocs %}

{% docs int_mobility_cases__closure_note %}
note flor closing the case
{% enddocs %}

{% docs int_mobility_cases__closure_reason_type %}
reason for closing the case
{% enddocs %}

{% docs int_mobility_cases__country %}
Country of user
{% enddocs %}

{% docs int_mobility_cases__current_process_assignee %}
name of the current process attached to the case assignee
{% enddocs %}

{% docs int_mobility_cases__current_process_description %}
description of the current process attached to the case
{% enddocs %}

{% docs int_mobility_cases__current_process_status %}
status of the current process attached to the case
{% enddocs %}

{% docs int_mobility_cases__current_process_type_name %}
type of the current process attached to the case
{% enddocs %}

{% docs int_mobility_cases__days_since_last_client_update %}
how many days have passed since the client was last updated
{% enddocs %}

{% docs int_mobility_cases__days_to_close %}
days from case creation to case closed at dates
{% enddocs %}

{% docs int_mobility_cases__deel_region %}
Deel region for the case country
{% enddocs %}

{% docs int_mobility_cases__first_shipping_agent_name %}
name of the agent that first shipped the case
{% enddocs %}

{% docs int_mobility_cases__has_ae_agent %}
boolean for the case having an AE agent attached
{% enddocs %}

{% docs int_mobility_cases__has_attorney_agent %}
boolean for the case having an Attorney agent attached
{% enddocs %}

{% docs int_mobility_cases__has_csm_agent %}
boolean for the case having a CSM agent attached
{% enddocs %}

{% docs int_mobility_cases__has_external_note %}
boolean for the case having a external note attached
{% enddocs %}

{% docs int_mobility_cases__has_gsc_agent %}
boolean for the case having a GSC agent attached
{% enddocs %}

{% docs int_mobility_cases__has_linked_cases %}
boolean for the case being linked to others
{% enddocs %}

{% docs int_mobility_cases__has_new_case %}
boolean for the case having a new case attached
{% enddocs %}

{% docs int_mobility_cases__has_paralegal_agent %}
boolean for the case having a Paralegal agent attached
{% enddocs %}

{% docs int_mobility_cases__has_previous_case %}
boolean for the case having a case created previously
{% enddocs %}

{% docs int_mobility_cases__has_print_and_ship_agent %}
boolean for the case having a Print & Ship agent attached
{% enddocs %}

{% docs int_mobility_cases__has_worker_signup %}
boolean for the case having the worker signed up
{% enddocs %}

{% docs int_mobility_cases__is_application_case %}
boolean for the case being part of a visa application process
{% enddocs %}

{% docs int_mobility_cases__is_completed %}
boolean for the case being completed with no cancellations or new cases
{% enddocs %}

{% docs int_mobility_cases__is_completed_before_eta %}
Boolean indicating whether the process was completed before the expected completion date
{% enddocs %}

{% docs int_mobility_cases__is_converted %}
boolean for the case hacing at least one paid quote
{% enddocs %}

{% docs int_mobility_cases__is_eta_breached %}
boolean for the case breaching its ETA
{% enddocs %}

{% docs int_mobility_cases__is_fast_track %}
boolean for the case being fast track based on case tags
{% enddocs %}

{% docs int_mobility_cases__is_for_client %}
boolean for the case being for clients
{% enddocs %}

{% docs int_mobility_cases__is_onboarding %}
is the case created during onboarding
{% enddocs %}

{% docs int_mobility_cases__is_previous_completed_case_application %}
boolean for the previous case created by the applicant being an application case
{% enddocs %}

{% docs int_mobility_cases__is_quote_approved %}
boolean for the case having an approved quote
{% enddocs %}

{% docs int_mobility_cases__is_vendor %}
boolean for the case being managed by vendor based on case tags
{% enddocs %}

{% docs int_mobility_cases__is_vendor_portal_case %}
boolean for the case being managed by a registered vendor in the vendor portal
{% enddocs %}

{% docs int_mobility_cases__is_worker_signup_expected %}
boolean for the case needing the worker to signup
{% enddocs %}

{% docs int_mobility_cases__last_external_note %}
last external note attached to the case
{% enddocs %}

{% docs int_mobility_cases__new_case_type_name %}
type of the case of the new case attached to this case
{% enddocs %}

{% docs int_mobility_cases__number_of_awaiting_documents_statuses %}
how many times the case has reverted back to awaiting document status
{% enddocs %}

{% docs int_mobility_cases__origin %}
how was the case created
{% enddocs %}

{% docs int_mobility_cases__previous_completed_case_type_name %}
case type for the last case completed for the current case applicant
{% enddocs %}

{% docs int_mobility_cases__salesforce_url %}
url to the case in salesforce
{% enddocs %}

{% docs int_mobility_cases__shipping_agent_name %}
name of the agent that last shipped the case
{% enddocs %}

{% docs int_mobility_cases__shown_to_applicant_after_closure %}
boolean for the case being shown to the applicant after closure
{% enddocs %}

{% docs int_mobility_cases__status %}
Current contract status. One of the following values: 

| status                        | description                                |
|-------------------------------|--------------------------------------------|
| new                           | Contract is new                            |
| onboarding                    | Contract is onboarding                     |
| under_review                  | Contract is under review                   |
| processing_payment            | Contract is processing payment             |
| in_progress                   | Contract is in progress                    |
| awaiting_deposit_payment      | Contract is awaiting deposit payment       |
| waiting_for_employee_contract | Contract is waiting for employee contract  |
| waiting_for_client_payment    | Contract is waiting for client payment     |
| waiting_for_eor_sign          | Contract is waiting for EOR signature      |
| waiting_for_contractor_sign   | Contract is waiting for contractor sign    |
| waiting_for_employee_sign     | Contract is waiting for employee signature |
| waiting_for_client_sign       | Contract is waiting for client signature   |
| completed                     | Contract is completed                      |
| user_cancelled                | Contract has been cancelled by the user    |
| rejected                      | Contract has been rejected                 |
{% enddocs %}

{% docs int_mobility_cases__sub_region %}
deel sub region for the case country
{% enddocs %}

{% docs int_mobility_cases__used_petition_ai %}
boolean for the case using ai petition tool
{% enddocs %}

{% docs int_mobility_cases__vendor_name %}
name of the vendor handling the case, based on case tags
{% enddocs %}

{% docs int_mobility_cases__closed_at %}
timestamp for record closure
{% enddocs %}

{% docs int_mobility_cases__completed_at %}
timestamp for record completion
{% enddocs %}

{% docs int_mobility_cases__converted_at %}
timestamp for record conversion
{% enddocs %}

{% docs int_mobility_cases__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs int_mobility_cases__current_process_last_status_change_at %}
timestamp for current process last status change
{% enddocs %}

{% docs int_mobility_cases__days_difference_to_expected_completion_date %}
difference in days between current date and records ETA
{% enddocs %}

{% docs int_mobility_cases__deleted_at %}
The timestamp when the process was marked as deleted
{% enddocs %}

{% docs int_mobility_cases__expected_completion_date %}
Expected date for the completion of the process
{% enddocs %}

{% docs int_mobility_cases__first_shipped_at %}
timestamp for record first shipped date
{% enddocs %}

{% docs int_mobility_cases__hidden_at %}
timestamp for record hidden date
{% enddocs %}

{% docs int_mobility_cases__last_client_updated_at %}
timestamp for records client last update
{% enddocs %}

{% docs int_mobility_cases__last_external_note_created_at %}
The timestamp when the last external note was created for the process
{% enddocs %}

{% docs int_mobility_cases__previous_case_completed_at %}
timestamp for previous applicant case completion
{% enddocs %}

{% docs int_mobility_cases__quote_approved_at %}
timestamp for records quote approval
{% enddocs %}

{% docs int_mobility_cases__shipped_at %}
The timestamp at which the case was moved to APPLICATION SHIPPED or APPLICATION SHIPPING status
{% enddocs %}

{% docs int_mobility_cases__updated_at %}
Timestamp when record was last updated
{% enddocs %}

