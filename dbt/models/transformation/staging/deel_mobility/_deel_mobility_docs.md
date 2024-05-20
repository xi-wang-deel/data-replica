{% docs deel_mobility_agents__agent_id %}
Mobility agent id
{% enddocs %}

{% docs deel_mobility_agents__profile_id %}
Profile id for an agent, a foreign key to the profile model
{% enddocs %}

{% docs deel_mobility_agents__role %}
Agent role
{% enddocs %}

{% docs deel_mobility_agents__created_at %}
Timestamp when agent was created
{% enddocs %}

{% docs deel_mobility_agents__updated_at %}
Timestamp when agent was updated
{% enddocs %}


{% docs deel_mobility_contracts__id %}
Contract id
{% enddocs %}

{% docs deel_mobility_contracts__company_id %}
Company id that created the contract, a foreign key to the company model
{% enddocs %}

{% docs deel_mobility_contracts__client_id %}
{% enddocs %}

{% docs deel_mobility_contracts__applicant_id %}
Visa applicant id for who has a working contract, a foreign key to the visa applicant model
{% enddocs %}

{% docs deel_mobility_contracts__contract_oid %}
Contract id, external key to the deel "contract.oid"
{% enddocs %}

{% docs deel_mobility_contracts__job_title %}
Job title for the contract
{% enddocs %}

{% docs deel_mobility_contracts__job_description %}
Job description for the contract
{% enddocs %}

{% docs deel_mobility_contracts__currency %}
Currency to use for this contract
{% enddocs %}

{% docs deel_mobility_contracts__work_country %}
Expected work country for the contract
{% enddocs %}

{% docs deel_mobility_contracts__salary %}
Expected salary for the contract
{% enddocs %}

{% docs deel_mobility_contracts__start_date %}
Expected working start date
{% enddocs %}

{% docs deel_mobility_contracts__created_at %}
Timestamp when contract was created
{% enddocs %}

{% docs deel_mobility_contracts__updated_at %}
Timestamp when contract was updated
{% enddocs %}



{% docs deel_mobility_profiles__id %}
Profile id, primary key for table
{% enddocs %}

{% docs deel_mobility_profiles__profile_id %}
Profile id, external key to the deel "profile"
{% enddocs %}

{% docs deel_mobility_profiles__user_id %}
User id, external key to the deel "Users"
{% enddocs %}

{% docs deel_mobility_profiles__full_name %}
Profile full name
{% enddocs %}

{% docs deel_mobility_profiles__first_name %}
Profile full name
{% enddocs %}

{% docs deel_mobility_profiles__last_name %}
Profile last name
{% enddocs %}

{% docs deel_mobility_profiles__type %}
Profile user type
{% enddocs %}

{% docs deel_mobility_profiles__email %}
Profile email
{% enddocs %}

{% docs deel_mobility_profiles__created_at %}
Timestamp when profile was created
{% enddocs %}

{% docs deel_mobility_profiles__updated_at %}
Timestamp when profile was updated
{% enddocs %}




{% docs deel_mobility_visa_applicants__id %}
Visa applicant id
{% enddocs %}

{% docs deel_mobility_visa_applicants__profile_id %}
Profile id, external key to the deel "profile"
{% enddocs %}

{% docs deel_mobility_visa_applicants__highest_education_level %}
Visa applicant highest education level
{% enddocs %}

{% docs deel_mobility_visa_applicants__residence_country %}
Visa applicant residence country
{% enddocs %}

{% docs deel_mobility_visa_applicants__nationality %}
Visa applicant nationality
{% enddocs %}

{% docs deel_mobility_visa_applicants__linked_in_url %}
Visa applicant linkedIn Url
{% enddocs %}

{% docs deel_mobility_visa_applicants__dependents %}
Visa applicant dependants that will need a visa
{% enddocs %}

{% docs deel_mobility_visa_applicants__birth_date %}
Visa applicant birth date
{% enddocs %}

{% docs deel_mobility_visa_applicants__citizenship %}
Visa applicant citizenship
{% enddocs %}

{% docs deel_mobility_visa_applicants__additional_details %}
Visa applicant additional details, includes highest education level and note
{% enddocs %}

{% docs deel_mobility_visa_applicants__created_at %}
Timestamp when visa applicant was created
{% enddocs %}

{% docs deel_mobility_visa_applicants__updated_at %}
Timestamp when visa applicant was updated
{% enddocs %}




{% docs deel_mobility_visas__id %}
Visa id
{% enddocs %}

{% docs deel_mobility_visas__applicant_id %}
Visa applicant id that received the visa, a foreign key to the visa applicant model
{% enddocs %}

{% docs deel_mobility_visas__type_id %}
Visa type id, a foreign key to the visa type model
{% enddocs %}

{% docs deel_mobility_visas__expiration_date %}
Visa expiration date
{% enddocs %}

{% docs deel_mobility_visas__created_at %}
Timestamp when visa was created
{% enddocs %}

{% docs deel_mobility_visas__updated_at %}
Timestamp when visa was updated
{% enddocs %}



{% docs deel_mobility_visa_types__id %}
Visa type id
{% enddocs %}

{% docs deel_mobility_visa_types__country %}
Visa type country
{% enddocs %}

{% docs deel_mobility_visa_types__name %}
Visa type name
{% enddocs %}

{% docs deel_mobility_visa_types__visa_requirements %}
Visa requirements and fees: specific visa requirements
{% enddocs %}

{% docs deel_mobility_visa_types__salary_currency %}
Visa requirements and fees: salary currency for requirement
{% enddocs %}

{% docs deel_mobility_visa_types__fee_currency %}
Visa requirements and fees: fee currency
{% enddocs %}

{% docs deel_mobility_visa_types__fee %}
Amount charged for the visa type
{% enddocs %}

{% docs deel_mobility_visa_types__support_type %}
Array with the types of support this visa type offers
{% enddocs %}

{% docs deel_mobility_visa_types__salary_minimum %}
Visa requirements and fees: minimum salary allowed for visa type
{% enddocs %}

{% docs deel_mobility_visa_types__maximum_timeline %}
Visa requirements and fees: maximum timeline for visa completion
{% enddocs %}

{% docs deel_mobility_visa_types__minimum_timeline %}
Visa requirements and fees: minimum timeline for visa completion
{% enddocs %}

{% docs deel_mobility_visa_types__visa_is_sponsored_by_deel %}
Whether or not the visa type is supported by deel
{% enddocs %}

{% docs deel_mobility_visa_types__salary_created_at %}
Timestamp when visa type was created
{% enddocs %}

{% docs deel_mobility_visa_types__updated_at %}
Timestamp when visa type was updated
{% enddocs %}


{% docs deel_mobility_visa_wait_list_requests__id %}
Visa wait list request id
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__profile_id %}
Profile id to contact with, external key to the deel "profile"
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__email %}
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__first_name %}
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__last_name %}
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__nationality %}
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__work_country %}
Work country, where visa is requested
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__start_date %}
Expected working start date
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__details %}
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__created_at %}
Timestamp when visa wait list request was created
{% enddocs %}

{% docs deel_mobility_visa_wait_list_requests__updated_at %}
Timestamp when visa wait list request was updated
{% enddocs %}


{% docs deel_mobility_support_requests__id %}
support_request Id
{% enddocs %}

{% docs deel_mobility_support_requests__jira_issue_id %}
Jira issue id for a support request
{% enddocs %}

{% docs deel_mobility_support_requests__authorization_id %}
Visa authorization id for a support request, a foreign key to the workflow authorization model
{% enddocs %}

{% docs deel_mobility_support_requests__assessment_id %}
Visa immigration assignment id for a support request, a foreign key to the visa immigration assessment model
{% enddocs %}

{% docs deel_mobility_support_requests__assignee_id %}
Assignee id for a support request, a foreign key to the profile model
{% enddocs %}

{% docs deel_mobility_support_requests__reporter_id %}
Reporter id for a support request, a foreign key to the profile model
{% enddocs %}

{% docs deel_mobility_support_requests__jira_issue_url %}
Jira issue url for a support request
{% enddocs %}

{% docs deel_mobility_support_requests__request_type %}
Request type for a support request
{% enddocs %}

{% docs deel_mobility_support_requests__description %}
Description of a support request
{% enddocs %}

{% docs deel_mobility_support_requests__expiration_date %}
Expiration date for a support request
{% enddocs %}

{% docs deel_mobility_support_requests__created_at %}
Timestamp when support request was created
{% enddocs %}

{% docs deel_mobility_support_requests__updated_at %}
Timestamp when support request was updated
{% enddocs %}


{% docs deel_mobility_visa_quotes__id %}
Quote Id
{% enddocs %}

{% docs deel_mobility_visa_quotes__assessment_id %}
Visa immigration assessment id, a foreign key to the visa immigration assessment model
{% enddocs %}

{% docs deel_mobility_visa_quotes__applicant_id %}
Visa applicant id, a foreign key to the visa applicant model
{% enddocs %}

{% docs deel_mobility_visa_quotes__invoice_id %}
Generated invoice ID for this quote
{% enddocs %}

{% docs deel_mobility_visa_quotes__visa_type_id %}
Visa type id, a foreign key to the visa type model
{% enddocs %}

{% docs deel_mobility_visa_quotes__quote_rejection_reason %}
Quote rejection reason
{% enddocs %}

{% docs deel_mobility_visa_quotes__status %}
quote status
{% enddocs %}

{% docs deel_mobility_visa_quotes__estimated_date %}
Estimated date to complete the visa application
{% enddocs %}

{% docs deel_mobility_visa_quotes__applicant_cost_currency %}
Currency of applicant cost quote
{% enddocs %}

{% docs deel_mobility_visa_quotes__dependent_cost_currency %}
Currency of dependent cost quote
{% enddocs %}

{% docs deel_mobility_visa_quotes__dependents_quantity %}
Number of applicants dependents
{% enddocs %}

{% docs deel_mobility_visa_quotes__applicant_cost_amount %}
Amount for applicant cost quote
{% enddocs %}

{% docs deel_mobility_visa_quotes__dependent_cost_amount %}
Amount for dependent cost quote
{% enddocs %}

{% docs deel_mobility_visa_quotes__acceptance_date %}
Acceptance date for quote
{% enddocs %}

{% docs deel_mobility_visa_quotes__created_at %}
Timestamp when quote was created
{% enddocs %}

{% docs deel_mobility_visa_quotes__updated_at %}
Timestamp when quote was updated
{% enddocs %}

{% docs deel_mobility_visa_quotes__processed_at %}
Date when the invoice was processed
{% enddocs %}

{% docs deel_mobility_visa_quotes__applicant_cost %}
Json object for applicant cost information
{% enddocs %}

{% docs deel_mobility_visa_quotes__dependent_cost %}
Json object for dependent cost information
{% enddocs %}


{% docs deel_mobility_visa_immigration_assessment_questions__id %}
VIA question primary key id
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessment_questions__assessment_id %}
Assessment id the questions belong to
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessment_questions__question %}
Question content asked
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessment_questions__answer %}
Answered content that applicant completes
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessment_questions__created_at %}
Time when the question was created
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessment_questions__updated_at %}
Time when the question was updated
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessment_questions__answered_at %}
Time when the question was answered
{% enddocs %}


{% docs deel_mobility_event_log__event_id %}
Activity event id
{% enddocs %}

{% docs deel_mobility_event_log__profile_id %}
Profile id for an activity event, a foreign key to the profile model
{% enddocs %}

{% docs deel_mobility_event_log__process_id %}
Generic ID through which this model can belong to multiple other models (Polymorphism)
{% enddocs %}

{% docs deel_mobility_event_log__type %}
The type of the activity event
{% enddocs %}

{% docs deel_mobility_event_log__created_at %}
Timestamp when activity event was created
{% enddocs %}

{% docs deel_mobility_event_log__updated_at %}
Timestamp when activity event was updated
{% enddocs %}

{% docs deel_mobility_event_log__details %}
Stores the information about an specific event (can have different information depending on the type of activity event)
{% enddocs %}


{% docs deel_mobility_notification_log__notification_id %}
notification event id
{% enddocs %}

{% docs deel_mobility_notification_log__profile_id %}
Profile id for a notification event, a foreign key to the profile model
{% enddocs %}

{% docs deel_mobility_notification_log__configuration_id %}
Configuration id for a notification event, a foreign key to the notification configuration model
{% enddocs %}

{% docs deel_mobility_notification_log__visa_applicant_document_id %}
Visa applicant document id for a notification event, a foreign key to the visa applicant document model
{% enddocs %}

{% docs deel_mobility_notification_log__created_at %}
Timestamp when notification event was created
{% enddocs %}

{% docs deel_mobility_notification_log__updated_at %}
Timestamp when notification event was updated
{% enddocs %}




{% docs deel_mobility_quote__quote_id %}
Quote identifier
{% enddocs %}

{% docs deel_mobility_quote__invoice_id %}
Generated invoice ID for the quote
{% enddocs %}

{% docs deel_mobility_quote__contract_id %}
contract id , a foreign key for the contracts model
{% enddocs %}

{% docs deel_mobility_quote__process_id %}
process identifier
{% enddocs %}

{% docs deel_mobility_quote__process_type %}
Process type identifier
{% enddocs %}

{% docs deel_mobility_quote__status %}
Quote status, see ServiceQuoteStatus enum for values
{% enddocs %}

{% docs deel_mobility_quote__description %}
Description or additional information about the quote
{% enddocs %}

{% docs deel_mobility_quote__note %}
Note for the rejection or removal of the quote
{% enddocs %}

{% docs deel_mobility_quote__monthly_fee %}
The subscription amount for the monthly management fee
{% enddocs %}

{% docs deel_mobility_quote__quote_accepted_at %}
Timestamp when the quote was accepted
{% enddocs %}

{% docs deel_mobility_quote__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs deel_mobility_quote__updated_at %}
Timestamp when record was last updated
{% enddocs %}

{% docs deel_mobility_quote__quote_processed_at %}
Timestamp when the invoice was processed or paid
{% enddocs %}




{% docs deel_mobility_quote_item__quote_item_id %}
Quote Item identifier
{% enddocs %}

{% docs deel_mobility_quote_item__quote_item_type_id %}
Quote Item type identifier, a foreign key for the Quote Item type model
{% enddocs %}

{% docs deel_mobility_quote_item__quote_id %}
Quote Id, a foreign key for the Quote model
{% enddocs %}

{% docs deel_mobility_quote_item__fee %}
Unit cost of the quote item
{% enddocs %}

{% docs deel_mobility_quote_item__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs deel_mobility_quote_item__updated_at %}
Timestamp when record was last updated
{% enddocs %}




{% docs deel_mobility_quote_item_type__quote_item_type_id %}
Quote Item Type identifier
{% enddocs %}

{% docs deel_mobility_quote_item_type__name %}
Quote Item Type name
{% enddocs %}

{% docs deel_mobility_quote_item_type__description %}
Quote Item Type description
{% enddocs %}

{% docs deel_mobility_quote_item_type__report_type %}
Quote Item type report type
{% enddocs %}

{% docs deel_mobility_quote_item_type__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs deel_mobility_quote_item_type__updated_at %}
Timestamp when record was last updated
{% enddocs %}




{% docs deel_mobility_quote_category__quote_category_id %}
Quote Category identifier
{% enddocs %}

{% docs deel_mobility_quote_category__quote_category_parent_id %}
Quote Category parent identifier (optional)
{% enddocs %}

{% docs deel_mobility_quote_category__name %}
Quote Category name
{% enddocs %}

{% docs deel_mobility_quote_category__tag %}
Quote Category tag.
{% enddocs %}

{% docs deel_mobility_quote_category__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs deel_mobility_quote_category__updated_at %}
Timestamp when record was last updated
{% enddocs %}

{% docs deel_mobility_quote_item_type_category__quote_item_type_id %}
Quote Item Type identifier, a forigen key for the quote item type model.
{% enddocs %}

{% docs deel_mobility_quote_item_type_category__quote_category_id %}
Quote Category identifier, a forigen key for the quote category model.
{% enddocs %}

{% docs deel_mobility_quote_item_type_category__service_quote_type %}
{% enddocs %}

{% docs deel_mobility_quote_item_type_category__category %}
{% enddocs %}

{% docs deel_mobility_quote_item_type_category__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs deel_mobility_quote_item_type_category__updated_at %}
Timestamp when record was last updated
{% enddocs %}

{% docs deel_mobility_visa_requirements__id %}
Visa requirement id
{% enddocs %}

{% docs deel_mobility_visa_requirements__visa_type_id %}
Visa type id, used to join to the visa types table
{% enddocs %}

{% docs deel_mobility_visa_requirements__experience %}
time of experience required for the visa
{% enddocs %}

{% docs deel_mobility_visa_requirements__education_level %}
education level required for the visa
{% enddocs %}

{% docs deel_mobility_visa_requirements__employment_duration %}
employment duration required for the visa
{% enddocs %}

{% docs deel_mobility_visa_requirements__salary_currency %}
Currency the salary will be paid in
{% enddocs %}

{% docs deel_mobility_visa_requirements__salary %}
Minimum salary required for the visa
{% enddocs %}

{% docs deel_mobility_visa_requirements__age %}
minimum age required for the visa
{% enddocs %}

# stg_deel_mobility__applications

{% docs stg_deel_mobility__applications__agent_id %}
"Agent identifier, a foreign key from Agent model"
{% enddocs %}

{% docs stg_deel_mobility__applications__jira_issue_id %}
"Id of the jira issue for this visa application"
{% enddocs %}

{% docs stg_deel_mobility__applications__visa_application_id %}
"Id of the application"
{% enddocs %}

{% docs stg_deel_mobility__applications__visa_immigration_assessment_id %}
"Visa Immigration assessment identifier, a foreign key from VisaImmigrationAssessment"
{% enddocs %}

{% docs stg_deel_mobility__applications__visa_type_id %}
"VisaType identifier, a foreign key from VisaType model"
{% enddocs %}

{% docs stg_deel_mobility__applications__is_active %}
"Boolean that indicates if the application is active"
{% enddocs %}

{% docs stg_deel_mobility__applications__jira_issue_url %}
"Link of the jira issue for this visa application"
{% enddocs %}

{% docs stg_deel_mobility__applications__status %}
"Status of the application"
{% enddocs %}

{% docs stg_deel_mobility__applications__created_at %}
"Timestamp for when the application was created"
{% enddocs %}

{% docs stg_deel_mobility__applications__expected_completion_date %}
"estimated completion date of the current application status"
{% enddocs %}

{% docs stg_deel_mobility__applications__updated_at %}
"Timestamp for when the application was last updated"
{% enddocs %}

{% docs stg_deel_mobility__applications___fivetran_deleted %}
""
{% enddocs %}

{% docs stg_deel_mobility__applications___fivetran_synced %}
""
{% enddocs %}

 # stg_deel_mobility__cases

{% docs stg_deel_mobility__cases__case_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__cases__organization_id %}
Unique ID for the organization that is requesting the case
{% enddocs %}

{% docs stg_deel_mobility__cases__country %}
Alpha 2 code for the country for which the case is requested
{% enddocs %}

{% docs stg_deel_mobility__cases__status %}
Current status of the case
{% enddocs %}

{% docs stg_deel_mobility__cases__new_case_id %}
Id of the new case created in replacement of current case
{% enddocs %}

{% docs stg_deel_mobility__cases__updated_by_id %}
Id of the user who last updated the case
{% enddocs %}

{% docs stg_deel_mobility__cases__closure_note %}
Detailed reason for closing the case
{% enddocs %}

{% docs stg_deel_mobility__cases__closure_reason_type %}
Reason for closing the case grouped by type
{% enddocs %}

{% docs stg_deel_mobility__cases__is_onboarding %}
If the case was created during onboarding
{% enddocs %}

{% docs stg_deel_mobility__cases__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__cases__updated_at %}
timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__cases__closed_at %}
timestamp for record closure
{% enddocs %}

{% docs stg_deel_mobility__cases__expected_completion_date %}
Date the case is expected to be completed at
{% enddocs %}

{% docs stg_deel_mobility__cases___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__case_types

{% docs stg_deel_mobility__case_types__case_type_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__case_types__case_type_name %}
Name of the case type
{% enddocs %}

{% docs stg_deel_mobility__case_types__case_type_friendly_name %}
Friendly name of the case type
{% enddocs %}

{% docs stg_deel_mobility__case_types__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__case_types__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__case_types___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__case_process_configs

{% docs stg_deel_mobility__case_process_configs__case_process_config_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__case_process_configs__config_order %}
Order in which the processes will be performed
{% enddocs %}

{% docs stg_deel_mobility__case_process_configs__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__case_process_configs__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__case_process_configs___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__process_types

{% docs stg_deel_mobility__process_types__process_type_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_types__process_type_name %}
Name of the process type
{% enddocs %}

{% docs stg_deel_mobility__process_types__process_type_friendly_name %}
Friendly name of the process type
{% enddocs %}

{% docs stg_deel_mobility__process_types__description %}
Description of the process type
{% enddocs %}

{% docs stg_deel_mobility__process_types__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_types__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__process_types___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__processes

{% docs stg_deel_mobility__processes__agent_id %}
ID of the agent assigned to the case
{% enddocs %}

{% docs stg_deel_mobility__processes__process_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__processes__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__processes__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__processes___fivetran_synced %}
""
{% enddocs %}

{% docs stg_deel_mobility__processes__csm_agent_id %}
Id of the CSM Agent supporting the process
{% enddocs %}

{% docs stg_deel_mobility__processes__gm_agent_id %}
Id of the GM Agent supporting the process
{% enddocs %}

{% docs stg_deel_mobility__processes__hrx_agent_id %}
Id of the HRX Agent supporting the process
{% enddocs %}

{% docs stg_deel_mobility__processes__last_process_status_update_id %}
Id of the last status update of the process
{% enddocs %}

{% docs stg_deel_mobility__processes__rejection_additional_details %}
Additional explanation as to why the process was rejected
{% enddocs %}

{% docs stg_deel_mobility__processes__rejection_reason %}
Reason for process rejection
{% enddocs %}

{% docs stg_deel_mobility__processes__expected_completion_date %}
Expected date for the completion of the process
{% enddocs %}



 # stg_deel_mobility__process_statuses

{% docs stg_deel_mobility__process_statuses__process_status_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_description %}
Description of the process status
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_friendly_name %}
Friendly name of the process status
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_kind %}
Process Status kind
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_name %}
Name of the process status
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_order %}
Order of the process status
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__process_statuses___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__process_status_updates

{% docs stg_deel_mobility__process_status_updates__author_id %}
Id of the agent who is performing the status update
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__created_by_id %}
Id of the agent who created the status update
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__note %}
Any notes the agent might have from the status change
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__process_status_update_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__estimated_completion_date %}
Estimated date for the status completion
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__document_files

{% docs stg_deel_mobility__document_files__file_id %}
Unique Id for the record
{% enddocs %}

{% docs stg_deel_mobility__document_files__s3_file_id %}
Unique ID for the file in the BE table
{% enddocs %}

{% docs stg_deel_mobility__document_files__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__document_files__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__document_files___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__documents

{% docs stg_deel_mobility__documents__document_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__documents__immigration_document_requirement_id %}
""
{% enddocs %}

{% docs stg_deel_mobility__documents__owner_id %}
Id of the user who uploaded the document
{% enddocs %}

{% docs stg_deel_mobility__documents__is_in_immigration_wallet %}
Boolean for the Document being uploaded in the immigration wallet
{% enddocs %}

{% docs stg_deel_mobility__documents__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__documents__updated_at %}
timestamp for record last updated
{% enddocs %}

{% docs stg_deel_mobility__documents___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__document_types

{% docs stg_deel_mobility__document_types__document_type_id %}
Unique ID for the Record
{% enddocs %}

{% docs stg_deel_mobility__document_types__country %}
Country for which the document type is valid
{% enddocs %}

{% docs stg_deel_mobility__document_types__document_type_name %}
Name of the document type
{% enddocs %}

{% docs stg_deel_mobility__document_types__estimated_timeline %}
How long does the document type take to obtain
{% enddocs %}

{% docs stg_deel_mobility__document_types__fee %}
How much does obtaining the document type cost
{% enddocs %}

{% docs stg_deel_mobility__document_types__fee_currency %}
Currency in which the fee is charged
{% enddocs %}

{% docs stg_deel_mobility__document_types__is_available_to_sponsor %}
Boolean for can a company sponsor this document type
{% enddocs %}

{% docs stg_deel_mobility__document_types__requirements %}
Array with requirement data
{% enddocs %}

{% docs stg_deel_mobility__document_types__support_type %}
What contract types does this document type support
{% enddocs %}

{% docs stg_deel_mobility__document_types__validity %}
Timeline for the document type validity
{% enddocs %}

{% docs stg_deel_mobility__document_types__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__document_types__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__document_types___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__immigration_wallet_versions

{% docs stg_deel_mobility__immigration_wallet_versions__immigration_wallet_id %}
""
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__immigration_wallet_version_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__has_expiration %}
Does the document have a expiration date
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__expiry_date %}
date for record expiration date
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__immigration_wallets

{% docs stg_deel_mobility__immigration_wallets__immigration_wallet_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__latest_version_id %}
Id for the latest versions of the wallet, foreign key to wallet versions table
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__version %}
What number version is the current document
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__process_quotes

{% docs stg_deel_mobility__process_quotes__invoice_id %}
Unique ID for the invoice related to the process quote
{% enddocs %}

{% docs stg_deel_mobility__process_quotes__invoice_public_id %}
Public Unique ID for the invoice related to the process quote
{% enddocs %}

{% docs stg_deel_mobility__process_quotes__quote_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_quotes__description %}
Quote description
{% enddocs %}

{% docs stg_deel_mobility__process_quotes__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_quotes__processed_at %}
timestamp for when the quote is processed
{% enddocs %}

{% docs stg_deel_mobility__process_quotes__updated_at %}
timestamp for last record update
{% enddocs %}

{% docs stg_deel_mobility__process_quotes___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__process_quote_items

{% docs stg_deel_mobility__process_quote_items__quote_item_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_quote_items__amount %}
Amount charged for this item
{% enddocs %}

{% docs stg_deel_mobility__process_quote_items__currency %}
Currency in which the amount is charged
{% enddocs %}

{% docs stg_deel_mobility__process_quote_items__usd_amount %}
Amount charged for this item in USD
{% enddocs %}

{% docs stg_deel_mobility__process_quote_items__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_quote_items__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__process_quote_items___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__quote_status_updates

{% docs stg_deel_mobility__quote_status_updates__quote_status_update_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__quote_status_updates__note %}
User created note about the quote status change
{% enddocs %}

{% docs stg_deel_mobility__quote_status_updates__status %}
new status for the quote
{% enddocs %}

{% docs stg_deel_mobility__quote_status_updates__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__quote_status_updates__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__quote_status_updates___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__rejection_reasons

{% docs stg_deel_mobility__rejection_reasons__rejection_reason_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__rejection_reasons__description %}
Description of the rejection reason
{% enddocs %}

{% docs stg_deel_mobility__rejection_reasons__rejection_reason_name %}
Name of the rejection reason
{% enddocs %}

{% docs stg_deel_mobility__rejection_reasons___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__process_document_submissions

{% docs stg_deel_mobility__process_document_submissions__author_id %}
Unique ID of the user who submitted the process document
{% enddocs %}

{% docs stg_deel_mobility__process_document_submissions__process_document_submission_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_document_submissions__note %}
Any notes that the uploader has
{% enddocs %}

{% docs stg_deel_mobility__process_document_submissions__status %}
Status of the document upload
{% enddocs %}

{% docs stg_deel_mobility__process_document_submissions__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_document_submissions__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__process_document_submissions___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__process_form_submissions

{% docs stg_deel_mobility__process_form_submissions__form_requirement_id %}

{% enddocs %}

{% docs stg_deel_mobility__process_form_submissions__form_submission_id %}

{% enddocs %}

{% docs stg_deel_mobility__process_form_submissions__process_form_submission_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_form_submissions__status %}
Status of the form submission
{% enddocs %}

{% docs stg_deel_mobility__process_form_submissions__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_form_submissions__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__process_form_submissions___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__country_requirement_processes

{% docs stg_deel_mobility__country_requirement_processes__country_requirement_process_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__country_requirement_processes__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__country_requirement_processes__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__country_requirement_processes___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__country_requirements

{% docs stg_deel_mobility__country_requirements__country_requirement_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__country_requirements__country %}
Country of the requirement
{% enddocs %}

{% docs stg_deel_mobility__country_requirements__created_at %}
timestamp of record creation
{% enddocs %}

{% docs stg_deel_mobility__country_requirements__updated_at %}
timestamp of record last update
{% enddocs %}

{% docs stg_deel_mobility__country_requirements___fivetran_synced %}
""
{% enddocs %}


# stg_deel_mobility__form_requirements

{% docs stg_deel_mobility__form_requirements__form_id %}
Unique ID for the form
{% enddocs %}

{% docs stg_deel_mobility__form_requirements__form_requirement_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__form_requirements__user_type %}
User type of the user who is submitting the form
{% enddocs %}

{% docs stg_deel_mobility__form_requirements__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__form_requirements__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__form_requirements___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__immigration_document_requirements

{% docs stg_deel_mobility__immigration_document_requirements__immigration_document_requirement_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__immigration_document_requirements__s3_file_id %}
Unique ID for the associated BE file
{% enddocs %}

{% docs stg_deel_mobility__immigration_document_requirements__description %}
Immigration Document Requirement Description
{% enddocs %}

{% docs stg_deel_mobility__immigration_document_requirements__requirement_type %}
What document is this requirement for
{% enddocs %}

{% docs stg_deel_mobility__immigration_document_requirements__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__immigration_document_requirements__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__immigration_document_requirements___fivetran_synced %}
""
{% enddocs %}

 # stg_deel_mobility__document_reviews_ai

{% docs stg_deel_mobility__document_reviews_ai__document_review_ai_id %}
unique id for the record
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai__rejection_reason %}
reason for document review rejection
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai__status %}
status of the record
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai__updated_by %}
public profile id of the user who updated the record
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai__updated_at %}
timestamp for last record update
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai___fivetran_synced %}
""
{% enddocs %}

# stg_deel_mobility__document_reviews_ai_attempt

{% docs stg_deel_mobility__document_reviews_ai_attempt__document_review_ai_attempt_id %}
unique id for the record
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai_attempt__s3_files_id %}
unique id for the file in the be
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai_attempt__data %}
additional information about the attempt
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai_attempt__is_approved_by_ai %}
boolean for the attempt result
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai_attempt__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai_attempt__updated_at %}
timestamp for last record update
{% enddocs %}

{% docs stg_deel_mobility__document_reviews_ai_attempt___fivetran_synced %}
""
{% enddocs %}




