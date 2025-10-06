# stg_deel_public__worker_document_acknowledgements

{% docs  deel_public_worker_document_acknowledgements__worker_document_acknowledgement_id %}
PK of the table
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__worker_document_requirement_id %}
Reference to the Worker Document Requirement entity
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__hris_profile_id %}
Reference to the HRIS Profile that acknowledges the document
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__profile_id %}
Reference to the Profile that acknowledges the document. This is added just to keep track of the hiring type, it will be deprecated. Use the HRIS Profile instead.
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__contract_id %}
Reference to the contract for which the document was acknowledged.
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__ip %}
<code><b>SENSITIVE</b></code> IP address during document acknowledgement
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__acknowledgement_date_time %}
Date when the document was acknowledged by the worker
{% enddocs %}