# int_mobility_contract_documents

{% docs int_mobility_contract_documents__unique_key %}
Unique key
{% enddocs %}

{% docs int_mobility_contract_documents__contract_oid %}
Public contract id
{% enddocs %}

{% docs int_mobility_contract_documents__document_id %}
Foreign key for identifying individual contract documents
{% enddocs %}

{% docs int_mobility_contract_documents__case_type_id %}
Technical ID of the case type associated with the document. Defines the type of case the document is related to (e.g., work visa, sponsorship, document review)
{% enddocs %}

{% docs int_mobility_contract_documents__case_type_name %}
Name of the case type associated with the document. Defines the type of case the document is related to (e.g., work visa, sponsorship, document review)
{% enddocs %}

{% docs int_mobility_contract_documents__document_type_id %}
Technical ID of the visa (mobility) document type, specifying the category or purpose of the document
{% enddocs %}

{% docs int_mobility_contract_documents__document_type_name %}
Name of the visa (mobility) document type, specifying the category or purpose of the document
{% enddocs %}

{% docs int_mobility_contract_documents__is_eor_mobility_document %}
Indicates whether the document is related to an EOR mobility case (e.g., work visa)
{% enddocs %}

{% docs int_mobility_contract_documents__case_created_at %}
Timestamp indicating when the case associated with this document was created 
{% enddocs %}