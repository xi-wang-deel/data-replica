# stg_deel_public__worker_document_signatures

{% docs deel_public_worker_document_signatures__worker_document_submission_id %}
PK of the table
{% enddocs %}

{% docs deel_public_worker_document_signatures__worker_document_requirement_id %}
Reference to the Worker Document Requirement entity
{% enddocs %}

{% docs deel_public_worker_document_signatures__profile_id %}
Reference to the Profile that signs the document. This is added just to keep track of the hiring type, it will be deprecated. Use the HRIS Profile instead
{% enddocs %}

{% docs deel_public_worker_document_signatures__hris_profile_id %}
Reference to the HRIS Profile whom the document belongs to
{% enddocs %}

{% docs deel_public_worker_document_signatures__employee_signature %}
Signature of the employee, sensitive.
{% enddocs %}

{% docs deel_public_worker_document_signatures__ip %}
IP address during document signing, sensitive.
{% enddocs %}

{% docs deel_public_worker_document_signatures__sign_date_time %}
Date when the document was signed by the employee.
{% enddocs %}