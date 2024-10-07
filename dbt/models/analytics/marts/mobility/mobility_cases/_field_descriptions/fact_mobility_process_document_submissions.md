# fact_mobility_process_document_submissions

{% docs fact_mobility_process_document_submissions__author_id %}
The unique identifier of the user who authored the document submission. This ID references the user who submitted the document within the mobility process.
{% enddocs %}

{% docs fact_mobility_process_document_submissions__document_owner_id %}
The unique identifier of the user who owns the document. This is typically the person for whom the document was submitted within the mobility process.
{% enddocs %}

{% docs fact_mobility_process_document_submissions__process_document_submission_id %}
The unique identifier for each document submission within the mobility process. This field ensures each submission is distinct and traceable in the data model.
{% enddocs %}

{% docs fact_mobility_process_document_submissions__created_at %}
The timestamp indicating when the document submission was created. This field helps track the timeline of document submissions within the mobility process.
{% enddocs %}

{% docs fact_mobility_process_document_submissions__document_created_at %}
The timestamp indicating when the document itself was created, as opposed to when it was submitted. This field is important for understanding the age of the document at the time of submission.
{% enddocs %}