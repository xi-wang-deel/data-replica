# stg_deel_public__admin_role_requests

{% docs int_platform_admin_role_requests__approved_or_rejected_last_timestamp %}
When the record was updated
{% enddocs %}

{% docs int_platform_admin_role_requests__time_spent_on_approval_or_rejection %}
When the record was updated
{% enddocs %}

# int_compliance_documents

{% docs int_compliance_documents__file_id %}
ID of the compliance document PK
{% enddocs %}

{% docs int_compliance_documents__requirement_id %}
ID of the compliance docs requirement that needs to be fufilled by employee
{% enddocs %}

{% docs int_compliance_documents__contractor_profile_id %}
ID of the profile of the employee
{% enddocs %}

{% docs int_compliance_documents__contract_id %}
ID of the contract related to the employee
{% enddocs %}

{% docs int_compliance_documents__contract_type %}
Type of the contract related to the employee
{% enddocs %}

{% docs int_compliance_documents__contract_type_main %}
Main type of the contract related to the employee
{% enddocs %}

{% docs int_compliance_documents__contract_type_group %}
Group type of the contract related to the employee
{% enddocs %}

{% docs int_compliance_documents__file_created_at %}
Timestamp of when the file was uploaded/delivered by the employee
{% enddocs %}

{% docs int_compliance_documents__title %}
Name of the document being uploaded/delivered by the employee
{% enddocs %}

{% docs int_compliance_documents__is_optional %}
Flag to whether it's optional to upload/deliver the compliance document
{% enddocs %}

{% docs int_compliance_documents__deel_fillable %}
Flag to whether the document is able to be filled on platform
{% enddocs %}

{% docs int_compliance_documents__deel_fillable_test_mode_enabled %}
Flag to whether we are testing the ability of document to be filled on platform
{% enddocs %}

{% docs int_compliance_documents__can_submit_on_platform %}
Flag condition taking into account when the fillable document was created to determine whether the document can actually be submitted on platform
{% enddocs %}

{% docs int_compliance_documents__is_submitted_on_platform %}
Flag to whether document was submitted on platform
{% enddocs %}

{% docs int_compliance_documents__state %}
US state where compliance document is required
{% enddocs %}

{% docs int_compliance_documents__country %}
Country where compliance document is required
{% enddocs %}

{% docs int_compliance_documents__first_rejection_reason %}
First rejection reason from rejection logs
{% enddocs %}

{% docs int_compliance_documents__first_rejection_reason_message %}
First detailed rejection reason from rejection logs
{% enddocs %}

{% docs int_compliance_documents__type %}
Type of worker uploading compliance document
{% enddocs %}

# int_profile_document_submissions

{% docs int_profile_document_submissions__profile_document_submissions_id %}
"Unique key for the profile document submissions"
{% enddocs %}

{% docs int_profile_document_submissions__profile_id %}
"User profile identifier of any profile type associated with the document submission."
{% enddocs %}

{% docs int_profile_document_submissions__file_id %}
"Primary Key - Unique identifier for the file submission"
{% enddocs %}

{% docs int_profile_document_submissions__profile_type %}
"Type of profile associated with the document submission"
{% enddocs %}

{% docs int_profile_document_submissions__file_created_at %}
"Timestamp indicating when this entry in the document submissions table was created"
{% enddocs %}

{% docs int_profile_document_submissions__file_type %}
"The type of file - either custom or compliance"
{% enddocs %}

{% docs int_profile_document_submissions__requested_at %}
"field which indicates when the file was requested"
{% enddocs %}

{% docs int_profile_document_submissions__profile_created_at %}
"date when the profile associated with the file was created"
{% enddocs %}