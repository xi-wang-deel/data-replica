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


