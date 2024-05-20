# deel_mobility_visa_types.sql

{% docs requirement_id %}
Id of the visa type requirement
{% enddocs %}

{% docs name %}
name of the record
{% enddocs %}

{% docs country %}
country code of the record
{% enddocs %}

{% docs fee_currency %}
Visa requirements and fees: fee currency
{% enddocs %}

{% docs fee %}
Amount charged for the visa type
{% enddocs %}

{% docs support_type %}
Array with the types of support this visa type offers
{% enddocs %}

{% docs visa_requirements %}
Requirements for the visa to be given to someone, deprecated column after country manager was released
{% enddocs %}

{% docs salary_currency %}
currency of the salary the visa will be in
{% enddocs %}

{% docs salary_minimum %}
Minimum salary permitted by the visa
{% enddocs %}

{% docs minimum_timeline %}
minimum time it takes to process a visa
{% enddocs %}

{% docs maximum_timeline %}
maximum time it takes to process a visa
{% enddocs %}

{% docs is_sponsored_by_deel %}
is the visa sponsored by deel
{% enddocs %}

{% docs created_at %}
timestamp of the record creation
{% enddocs %}

{% docs updated_at %}
timestamp of the last record update
{% enddocs %}

{% docs salary_required %}
minimum salary for the visa
{% enddocs %}

{% docs age_required %}
minimum age for the visa
{% enddocs %}

{% docs experience_required %}
time of experience required for the visa
{% enddocs %}

{% docs education_level_required %}
education level required for the visa
{% enddocs %}

{% docs salary_currency_required %}
salary currency required for the visa
{% enddocs %}

{% docs employment_duration_required %}
employment duration required for the visa
{% enddocs %}

# deel_mobility_application_stage_duration

{% docs deel_mobility_application_stage_duration__id %}
Visa immigration assessment id
{% enddocs %}

{% docs deel_mobility_application_stage_duration__hours_to_process %}
A field which represents the duration in hours that it takes to process a particular stage of the mobility application
{% enddocs %}

{% docs deel_mobility_application_stage_duration__is_last_stage %}
A boolean which indicates whether the stage in question is the final stage of the mobility application process
{% enddocs %}

{% docs deel_mobility_application_stage_duration__status %}
Visa immigration assessment status
{% enddocs %}

{% docs deel_mobility_application_stage_duration__unique_key %}
Unique key for each row in model, a surrogate key of va id and contract id
{% enddocs %}


# deel_mobility_process_stage_duration

{% docs deel_mobility_process_stage_duration__process_id %}
Unique ID for the process
{% enddocs %}

{% docs deel_mobility_process_stage_duration__is_last_stage %}
if the current stage means it is the last in the process
{% enddocs %}

{% docs deel_mobility_process_stage_duration__minutes_in_status %}
how many minutes has the process been in this status
{% enddocs %}

{% docs deel_mobility_process_stage_duration__next_status %}
what is the status that followed the current one
{% enddocs %}

{% docs deel_mobility_process_stage_duration__process_status_name %}
Name of the process status
{% enddocs %}

{% docs deel_mobility_process_stage_duration__unique_key %}
unique ID for the record
{% enddocs %}

{% docs deel_mobility_process_stage_duration__next_status_updated_at %}
timestamp for when the process changed status
{% enddocs %}

{% docs deel_mobility_process_stage_duration__updated_at %}
Timestamp for record last updated time
{% enddocs %}


# deel_mobility_processes

{% docs deel_mobility_processes__agent_id %}
ID of the agent assigned to the case
{% enddocs %}

{% docs deel_mobility_processes__csm_agent_id %}
Id of the CSM Agent supporting the process"
{% enddocs %}

{% docs deel_mobility_processes__gm_agent_id %}
Id of the GM Agent supporting the process"
{% enddocs %}

{% docs deel_mobility_processes__hrx_agent_id %}
Id of the HRX Agent supporting the process"
{% enddocs %}

{% docs deel_mobility_processes__last_status_changed_by_id %}
id of the agent in charge of changing the last status of the process
{% enddocs %}

{% docs deel_mobility_processes__process_id %}
Unique ID for the record
{% enddocs %}

{% docs deel_mobility_processes__is_closed %}
Boolean for the process being closed
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_application_preparation %}
minutes the process spent in application preparation stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_awaiting_applicant %}
minutes the process spent in awaiting applicant stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_awaiting_documents %}
minutes the process spent in awaiting documents stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_awaiting_information %}
minutes the process spent in awaiting information stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_document_review %}
minutes the process spent in document review stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_eligible %}
minutes the process spent in eligible stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_in_review %}
minutes the process spent in in review stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_local_procedures %}
minutes the process spent in local procedures stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_new %}
minutes the process spent in new stage
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_progress %}
minutes that passed between the process open date and the current date or the closed date whichever is sooner
{% enddocs %}

{% docs deel_mobility_processes__minutes_in_with_authorities %}
minutes the process spent in with authorities stage
{% enddocs %}

{% docs deel_mobility_processes__process_status_kind %}
Process Status kind
{% enddocs %}

{% docs deel_mobility_processes__process_status_name %}
Name of the process status
{% enddocs %}

{% docs deel_mobility_processes__process_type_name %}
Name of the process type
{% enddocs %}

{% docs deel_mobility_processes__rejection_additional_details %}
Additional explanation as to why the process was rejected
{% enddocs %}

{% docs deel_mobility_processes__rejection_reason %}
Reason for process rejection
{% enddocs %}

{% docs deel_mobility_processes__closed_at %}
timestamp for record closure
{% enddocs %}

{% docs deel_mobility_processes__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_mobility_processes__expected_completion_date %}
Expected date for the completion of the process
{% enddocs %}

{% docs deel_mobility_processes__last_status_change_at %}
Timestamp for the record last updated status
{% enddocs %}

{% docs deel_mobility_processes__updated_at %}
Timestamp for record last updated time
{% enddocs %}


# deel_mobility_cases

{% docs deel_mobility_cases__applicant_id %}
Visa applicant id
{% enddocs %}

{% docs deel_mobility_cases__case_id %}
Unique ID for the record
{% enddocs %}

{% docs deel_mobility_cases__contract_oid %}
Contract id, external key to the deel "contract.oid"
{% enddocs %}

{% docs deel_mobility_cases__new_case_id %}
Id of the new case created in replacement of current case
{% enddocs %}

{% docs deel_mobility_cases__organization_id %}
Unique ID for the organization that is requesting the case
{% enddocs %}

{% docs deel_mobility_cases__updated_by_id %}
Id of the user who last updated the case
{% enddocs %}

{% docs deel_mobility_cases__case_type_name %}
Name of the case type
{% enddocs %}

{% docs deel_mobility_cases__closure_note %}
Detailed reason for closing the case
{% enddocs %}

{% docs deel_mobility_cases__closure_reason_type %}
Reason for closing the case grouped by type
{% enddocs %}

{% docs deel_mobility_cases__country %}
Alpha 2 code for the country for which the case is requested
{% enddocs %}

{% docs deel_mobility_cases__days_to_close %}
how many days it took for our agents to close the case
{% enddocs %}

{% docs deel_mobility_cases__deel_region %}
Region the country is in, as defined by the RevOps team
{% enddocs %}

{% docs deel_mobility_cases__has_new_case %}
Was the case replaced by a new one at closure
{% enddocs %}

{% docs deel_mobility_cases__is_onboarding %}
If the case was created during onboarding
{% enddocs %}

{% docs deel_mobility_cases__new_case_type_name %}
what type of case was created in replacement of this one
{% enddocs %}

{% docs deel_mobility_cases__status %}
Current status of the case
{% enddocs %}

{% docs deel_mobility_cases__sub_region %}
Sub-region the country is in, as defined by the RevOps team
{% enddocs %}

{% docs deel_mobility_cases__closed_at %}
timestamp for record closure
{% enddocs %}

{% docs deel_mobility_cases__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_mobility_cases__days_difference_to_expected_completion_date %}
Amount of days between processed date and expected completion date
{% enddocs %}

{% docs deel_mobility_cases__expected_completion_date %}
Date the case is expected to be completed at
{% enddocs %}

{% docs deel_mobility_cases__updated_at %}
Timestamp for record last updated time
{% enddocs %}


# deel_mobility_process_quotes

{% docs deel_mobility_process_quotes__is_invoice_paid %}
Boolean for the invoice being paid
{% enddocs %}

{% docs deel_mobility_process_quotes__quote_id %}
Unique ID for the record
{% enddocs %}

{% docs deel_mobility_process_quotes__invoice_amount %}
Amount invoiced for the quote
{% enddocs %}

{% docs deel_mobility_process_quotes__invoice_amount_usd %}
Amount invoiced for the quote in USD
{% enddocs %}

{% docs deel_mobility_process_quotes__is_processed %}
Boolean for has the quote been processed
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_in_awaiting_payment %}
how many minutes has the invoice spent in awaiting payment status
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_in_pending_approval %}
how many minutes has the invoice spent in pending approval status
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_in_rejected %}
how many minutes has the invoice spent in rejected status
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_to_pay %}
how many minutes it took the client to pay the invoice since creation
{% enddocs %}

{% docs deel_mobility_process_quotes__minutes_to_process %}
how many minutes it took for the quote to be processed
{% enddocs %}

{% docs deel_mobility_process_quotes__status %}
current status of the quote according to quote status table
{% enddocs %}

{% docs deel_mobility_process_quotes__created_at %}
Timestamp when the invoice record was created
{% enddocs %}

{% docs deel_mobility_process_quotes__paid_at %}
timestamp when client paid
{% enddocs %}

{% docs deel_mobility_process_quotes__processed_at %}
date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status
{% enddocs %}


 # deel_mobility_process_quote_items

{% docs deel_mobility_process_quote_items__quote_item_id %}
Unique ID for the record
{% enddocs %}

{% docs deel_mobility_process_quote_items__amount %}
Amount charged for this item
{% enddocs %}

{% docs deel_mobility_process_quote_items__description %}
Quote Item Type description
{% enddocs %}

{% docs deel_mobility_process_quote_items__quote_item_type_name %}
The quote item type
{% enddocs %}

{% docs deel_mobility_process_quote_items__report_type %}
Quote Item type report type
{% enddocs %}

{% docs deel_mobility_process_quote_items__usd_amount %}
Amount charged for this item in USD
{% enddocs %}

{% docs deel_mobility_process_quote_items__created_at %}
Timestamp when record was created
{% enddocs %}


 # deel_mobility_immigration_wallets

{% docs deel_mobility_immigration_wallets__document_id %}
Unique ID for the record document
{% enddocs %}

{% docs deel_mobility_immigration_wallets__immigration_wallet_id %}
Unique ID for the record
{% enddocs %}

{% docs deel_mobility_immigration_wallets__owner_id %}
Id of the user who uploaded the document
{% enddocs %}

{% docs deel_mobility_immigration_wallets__country_requirements_country %}
country of the requirement
{% enddocs %}

{% docs deel_mobility_immigration_wallets__document_type_country %}
country of the document type
{% enddocs %}

{% docs deel_mobility_immigration_wallets__has_expiration %}
Does the document have a expiration date
{% enddocs %}

{% docs deel_mobility_immigration_wallets__immigration_document_requirement_description %}
description of the document requirement
{% enddocs %}

{% docs deel_mobility_immigration_wallets__immigration_document_requirement_type %}
what type of immigration document requirement is this record for
{% enddocs %}

{% docs deel_mobility_immigration_wallets__process_type_name %}
Name of the process type
{% enddocs %}

{% docs deel_mobility_immigration_wallets__version %}
What number version is the current document
{% enddocs %}

{% docs deel_mobility_immigration_wallets__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_mobility_immigration_wallets__expiry_date %}
date for record expiration date
{% enddocs %}

{% docs deel_mobility_immigration_wallets__last_version_created_at %}
what time was the latest version of the document created at
{% enddocs %}


 # deel_mobility_document_types

{% docs deel_mobility_document_types__document_type_id %}
Unique ID for the Record
{% enddocs %}

{% docs deel_mobility_document_types__country %}
Country for which the document type is valid
{% enddocs %}

{% docs deel_mobility_document_types__document_type_name %}
Name of the document type
{% enddocs %}

{% docs deel_mobility_document_types__estimated_timeline %}
How long does the document type take to obtain
{% enddocs %}

{% docs deel_mobility_document_types__fee %}
How much does obtaining the document type cost
{% enddocs %}

{% docs deel_mobility_document_types__fee_currency %}
Currency in which the fee is charged
{% enddocs %}

{% docs deel_mobility_document_types__is_available_to_sponsor %}
Boolean for can a company sponsor this document type
{% enddocs %}

{% docs deel_mobility_document_types__support_type %}
What contract types does this document type support
{% enddocs %}

{% docs deel_mobility_document_types__validity %}
Timeline for the document type validity
{% enddocs %}

{% docs deel_mobility_document_types__created_at %}
timestamp for record creation
{% enddocs %}

{% docs deel_mobility_document_types__updated_at %}
timestamp for record last update
{% enddocs %}

 # deel_mobility_process_document_submissions

{% docs deel_mobility_process_document_submissions__author_id %}
Unique ID of the user who submitted the process document
{% enddocs %}

{% docs deel_mobility_process_document_submissions__document_owner_id %}
ID of the person who submitted the document
{% enddocs %}

{% docs deel_mobility_process_document_submissions__process_document_submission_id %}
Unique ID for the record
{% enddocs %}

{% docs deel_mobility_process_document_submissions__created_at %}
timestamp for record creation
{% enddocs %}

{% docs deel_mobility_process_document_submissions__document_created_at %}
timestamp for document creation
{% enddocs %}

 # deel_mobility_ai_document_reviews

{% docs deel_mobility_ai_document_reviews__document_id %}
Unique ID for the record
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__document_review_ai_id %}
Unique id for the record
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__updated_by_id %}
Id of the person who updated the document review result
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__ai_result %}
what was the outcome of the AI result, was it correct or not
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__number_of_attempts %}
how many times did the user go through for its document check
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__rejection_reason %}
reason for document review rejection
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__status %}
status of the record
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__was_approved_by_ai %}
boolean for if the document was finally approved by AI
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__created_at %}
timestamp for record creation
{% enddocs %}

{% docs deel_mobility_ai_document_reviews__updated_at %}
timestamp for last record update
{% enddocs %}
