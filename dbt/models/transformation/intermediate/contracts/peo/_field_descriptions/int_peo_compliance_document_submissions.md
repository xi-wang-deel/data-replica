# int_peo_compliance_document_submissions

{% docs int_peo_compliance_document_submissions__unique_key %}
Unique identifier for the submission of the compliance document for the contract
{% enddocs %}

{% docs int_peo_compliance_document_submissions__contract_id %}
Numerical contract ID from Deel platform
{% enddocs %}

{% docs int_peo_compliance_document_submissions__contract_requirement_id %}
foreign key if the submission is related to a contract requirement
{% enddocs %}

{% docs int_peo_compliance_document_submissions__peo_file_submission_id %}
Table row identification value
{% enddocs %}

{% docs int_peo_compliance_document_submissions__is_optional %}
Indicates if submission is optional
{% enddocs %}

{% docs int_peo_compliance_document_submissions__is_required_immediately %}
Indicates if submission is required immediately
{% enddocs %}

{% docs int_peo_compliance_document_submissions__is_required_in_30_days %}
Indicates if submission is required within 30 days
{% enddocs %}

{% docs int_peo_compliance_document_submissions__is_submitted %}
Indicates if document has been submitted
{% enddocs %}

{% docs int_peo_compliance_document_submissions__required_type %}
Indicates if it is required or optional and when
{% enddocs %}

{% docs int_peo_compliance_document_submissions__title %}
title to display
{% enddocs %}

{% docs int_peo_compliance_document_submissions__submitted_at %}
Timestamp indicating when requirement has been submitted
{% enddocs %}