{% docs deel_public__employee_tax_document_approvals__employee_tax_document_approval_id %}
Primary key for each record, custom generated in this model
{% enddocs %}

{% docs deel_public__employee_tax_document_approvals__user_id %}
Related id to user table
{% enddocs %}

{% docs deel_public__employee_tax_document_approvals__employee_tax_document_id %}
Related id to employee_tax_document table
{% enddocs %}

{% docs deel_public__employee_tax_document_approvals__approved_at %}
Created_at field for when approval event was generated
{% enddocs %}




{% docs deel_public__employee_tax_documents__employee_tax_document_id %}
Primary key for each record
{% enddocs %}

{% docs deel_public__employee_tax_documents__eor_contract_id %}
Related id to eor_contract table in public
{% enddocs %}

{% docs deel_public__employee_tax_documents__tax_document_package_id %}
Related id to employee_tax_document_packages table
{% enddocs %}

{% docs deel_public__employee_tax_documents__rejected_by_id %}
Related user id to profile table in public
{% enddocs %}

{% docs deel_public__employee_tax_documents__uploader_id %}
Related user id to profile table in public
{% enddocs %}

{% docs deel_public__employee_tax_documents__gp_contract_id %}
Id of GP contract
{% enddocs %}

{% docs deel_public__employee_tax_documents__published_by %}
Related user id to profile table in public
{% enddocs %}

{% docs deel_public__employee_tax_documents__status %}
Status of document
{% enddocs %}

{% docs deel_public__employee_tax_documents__file %}
Name of file
{% enddocs %}

{% docs deel_public__employee_tax_documents__published_at %}
Date when tax document has been published
{% enddocs %}

{% docs deel_public__employee_tax_documents__rejected_at %}
Date when tax document has been rejected
{% enddocs %}

{% docs deel_public__employee_tax_documents__created_at %}
Timestamp for when record was created
{% enddocs %}

{% docs deel_public__employee_tax_documents__updated_at %}
Timestamp for when record was updated
{% enddocs %}




{% docs deel_public__employee_tax_document_packages__employee_tax_document_package_id %}
Primary key for each record
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__client_legal_entity_id %}
legal entity id
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__uploader_id %}
ID of uploader
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__upload_status %}
Status of upload
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__file %}
Related user id to profile table in public
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__document_type %}
Type of document
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__country %}
Country for package
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__experience_type %}
Indicates if package is EOR or GP related
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__year %}
Year
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__created_at %}
Timestamp for when record was created
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__updated_at %}
Timestamp for when record was updated
{% enddocs %}
