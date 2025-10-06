# stg_deel_public__compliance_docs_validation_logs

{% docs stg_deel_public__compliance_docs_validation_logs__compliance_doc_validation_id %}
Unique Identifier for each document validation. Primary key of this model.
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__public_id %}
Public identifier of the document validation
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__contract_id %}
ID of the employee contract that the document has been submitted for
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__s3_key %}
S3 bucket location that the document is stored in
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__document_type %}
Type of document that has been submitted for validation eg. passport
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_submitted_with_failure %}
Boolean to indicate whether the document validation was submitted with a failure
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_validation_passed %}
Boolean to indicate whether the document validation passed
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_rejected_for_wrong_document %}
Boolean to indicate whether the document had the rejection reason 'WRONG_DOCUMENT'
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_rejected_for_poor_quality %}
Boolean to indicate whether the document had the rejection reason 'POOR_QUALITY'
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_rejected_for_document_expired %}
Boolean to indicate whether the document had the rejection reason 'DOCUMENT_EXPIRED'
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_rejected_for_inaccurate_data %}
Boolean to indicate whether the document had the rejection reason 'INACCURATE_DATA'
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__has_valid_date_of_birth %}
Boolean to indicate whether the validation could find a valid date of birth on the document
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__has_valid_first_name %}
Boolean to indicate whether the validation could find a valid first name on the document
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__has_valid_last_name %}
Boolean to indicate whether the validation could find a valid last name on the document
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__has_valid_nationality %}
Boolean to indicate whether the validation could find a valid nationality on the document
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__validation_expires_at %}
Timestamp of when the document validation expires. This is 15 days after the validation was created.
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__validation_updated_at %}
Timestamp of when the document validation was last updated
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__validation_created_at %}
Timestamp of when the document validation was created
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__rejection_reasons %}
Raw JSON field that lists the rejection reasons linked to the document validation 
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__verification_response %}
Raw variant field that contains all details of the validation
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__ai_service %}
Source of the AI validation; either FIRSTWORK (external provider) or INTERNAL
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__firstwork_rejection_reason %}
Valid only for records where ai_service = 'FIRSTWORK', free text field containing the rejection reason
{% enddocs %}