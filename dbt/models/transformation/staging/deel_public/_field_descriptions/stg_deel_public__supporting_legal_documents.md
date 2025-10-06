# stg_deel_public__supporting_legal_documents

{% docs stg_deel_public__supporting_legal_documents__client_legal_entity_id %}
The legal entity of the client who signed this document
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__contractor_legal_entity_id %}
The legal entity of the contractor who signed this document, usually Deel
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__document_template_id %}
Reference to the supporting document template
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__old_id %}
Temp column with EORAddon id to be able to track possible migration bugs
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__related_document_id %}
Reference to the related document in case the documents are connected with each other
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__signature_id %}
Join key to document_signatures
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__supporting_legal_document_id %}
Unique identifier for supporting legal document
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__template_instance_id %}
Template instance id (references eor_experience.template_instances)
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__attachment %}
Name of the file attachment, if it is present it means there was a non-standard (custom) file uploaded
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__domains %}
The domains to which this document belongs
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__file_path %}
S3 path to the document
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__is_migrated %}
If the document is migrated from old structure
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__type %}
Type of the document, e.g. MSA addendum
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__effective_date %}
The effective date of this document
{% enddocs %}