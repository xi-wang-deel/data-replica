# fact_legal_entity_document_requests

{% docs fact_legal_entity_document_requests__document_request_id %}
Unique identifier for the document request, generated using `uuid_generate_v4()`
{% enddocs %}

{% docs fact_legal_entity_document_requests__legal_entity_document_requirements_id %}
Reference to the Legal Entity Document Requirement entity (legal_entity_document_requirements.id)
{% enddocs %}

{% docs fact_legal_entity_document_requests__organization_id %}
Reference to the Organization model (Organizations.id)
{% enddocs %}

{% docs fact_legal_entity_document_requests__legal_entity_document_submission_id %}
Reference to the LegalEntityDocumentSubmission model (legal_entity_document_submissions.id), may be null
{% enddocs %}

{% docs fact_legal_entity_document_requests__legal_entity_id %}
Reference to the LegalEntity model (LegalEntities.id)
{% enddocs %}

{% docs fact_legal_entity_document_requests__matched_country %}
Country code of the document’s country, referencing the country codes in the `countries` table
{% enddocs %}

{% docs fact_legal_entity_document_requests__time_to_be_submitted %}
Indicates the time the document is required to be submitted
{% enddocs %}

{% docs fact_legal_entity_document_requests__status %}
Indicates the status of the current request. Uses the enum type `external_data.enum_legal_entity_document_requests_status`
{% enddocs %}

{% docs fact_legal_entity_document_requests__legal_entity_document_requirements_name %}
Name of the Legal Entity Document Requirement related to the request
{% enddocs %}

{% docs fact_legal_entity_document_requests__reviewed_at %}
Timestamp indicating when the request was reviewed
{% enddocs %}

{% docs fact_legal_entity_document_requests__submitted_at %}
Timestamp indicating when the documents were submitted
{% enddocs %}

{% docs fact_legal_entity_document_requests__created_at %}
Timestamp indicating when the entry was created. Default value is `now()`
{% enddocs %}

{% docs fact_legal_entity_document_requests__updated_at %}
Timestamp indicating the last time the entry was updated. Default value is `now()`
{% enddocs %}

{% docs fact_legal_entity_document_requests__is_approval_required %}
Indicates if the submitted documents of requirement requires approvement
{% enddocs %}

{% docs fact_legal_entity_document_requests__is_submission_required %}
Indicates if the submission of documents is required
{% enddocs %}

{% docs fact_legal_entity_document_requests__reviewed_by_user_email %}
Email of the user, who reviewed the document
{% enddocs %}

{% docs fact_legal_entity_document_requests__submitted_by_profile_email %}
Email of the profile, who submitted the document
{% enddocs %}