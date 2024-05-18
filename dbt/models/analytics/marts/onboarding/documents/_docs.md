# dim_organization_document_status

{% docs dim_organization_document_status__dim_organization_document_status_id %}
unique key
{% enddocs %}

{% docs dim_organization_document_status__file_id %}
reference to the uploaded file
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirement_checks_id %}
""
{% enddocs %}

{% docs dim_organization_document_status__description %}
""
{% enddocs %}

{% docs dim_organization_document_status__description__legal_entity_document_requirements_id %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirement_locations_id %}
reference to the legal entity document requirement entity
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirements_template_file_id %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_submission_checks_id %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_submissions_id %}
""
{% enddocs %}

{% docs dim_organization_document_status__organization_id %}
""
{% enddocs %}

{% docs dim_organization_document_status__reviewed_by_user_id %}
who last reviewed the document - reference to the user model
{% enddocs %}

{% docs dim_organization_document_status__submitted_by_profile_id %}
who submitted the document - reference to the profile model
{% enddocs %}

{% docs dim_organization_document_status__does_require_approval %}
""
{% enddocs %}

{% docs dim_organization_document_status__does_require_submission %}
""
{% enddocs %}

{% docs dim_organization_document_status__is_checked %}
indicates if the check is compliant
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirement_checks_description %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirement_locations_country %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirement_locations_province %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirements_name %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirements_ownership_email %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirements_product_type %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_submission_checks_description %}
""
{% enddocs %}

{% docs dim_organization_document_status__rejection_reason %}
"reason of rejected status
{% enddocs %}

{% docs dim_organization_document_status__status %}
indicates the status of the submission
{% enddocs %}

{% docs dim_organization_document_status__submission_reason %}
reason why documents were (re)submitted
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirement_checks_created_at %}
""
{% enddocs %}

{% docs dim_organization_document_status__check_type %}
indicates the type of check	
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirements_published_at %}
when the requirement was published
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirements_applicable_stage %}
the moment that the requirement is applicable
{% enddocs %}

{% docs dim_organization_document_status__target_entities %}
what legal entities will receive the requirement
{% enddocs %}

{% docs dim_organization_document_status__enabled_submitters %}
who is allowed to submit the documents
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_submission_created_at %}
timestamp for submission creation
{% enddocs %}

{% docs dim_organization_document_status__days_to_check %}
"Indicates the time span between a document's submission and its review completion"
{% enddocs %}

{% docs dim_organization_document_status__days_to_upload %}
"Calculates the time taken to upload a document, based on the difference between either the organization's creation or requirement publication date and the submission date"
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirements_id %}
""
{% enddocs %}

{% docs dim_organization_document_status__is_approval_required %}
""
{% enddocs %}

{% docs dim_organization_document_status__is_submission_required %}
""
{% enddocs %}

{% docs dim_organization_document_status__was_uploaded_in_time %}
"A Boolean value showing if a document was submitted before a specified stage, like the first payroll"
{% enddocs %}

{% docs dim_organization_document_status__first_payroll_at %}
"timestamp of first payroll per organization"
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_created_at %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_requirements_created_at %}
""
{% enddocs %}

{% docs dim_organization_document_status__legal_entity_document_submission_checks_created_at %}
""
{% enddocs %}

# dim_profile_document_submissions


{% docs dim_profile_document_submissions__profile_document_submissions_id %}
"Unique key for the profile document submissions"
{% enddocs %}

{% docs dim_profile_document_submissions__profile_id %}
"User profile identifier of any profile type associated with the document submission."
{% enddocs %}

{% docs dim_profile_document_submissions__file_id %}
"Primary Key - Unique identifier for the file submission"
{% enddocs %}

{% docs dim_profile_document_submissions__profile_type %}
"Type of profile associated with the document submission"
{% enddocs %}

{% docs dim_profile_document_submissions__file_created_at %}
"Timestamp indicating when this entry in the document submissions table was created"
{% enddocs %}

{% docs dim_profile_document_submissions__profile_created_at %}
"date when the profile associated with the file was created"
{% enddocs %}

{% docs dim_profile_document_submissions__requested_at %}
"field which indicates when the file was requested"
{% enddocs %}

{% docs dim_profile_document_submissions__file_type %}
"The type of file - either custom or compliance"
{% enddocs %}



