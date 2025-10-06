
# int_compliance_documents

{% docs int_compliance_documents__unique_key %}
PK
{% enddocs %}

{% docs int_compliance_documents__file_id %}
ID of the compliance document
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

{% docs int_compliance_documents__file_updated_at %}
Timestamp of when the file was updated by the employee
{% enddocs %}

{% docs int_compliance_documents__file_approved_at %}
Timestamp of when the file was approved
{% enddocs %}

{% docs int_compliance_documents__file_first_rejected_at %}
Timestamp of when the file was first rejected
{% enddocs %}

{% docs int_compliance_documents__title %}
Name of the document being uploaded/delivered by the employee
{% enddocs %}

{% docs int_compliance_documents__description %}
Description of the document being uploaded/delivered by the employee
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
