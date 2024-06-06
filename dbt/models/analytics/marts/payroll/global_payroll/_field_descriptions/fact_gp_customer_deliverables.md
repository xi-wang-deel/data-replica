

# fact_gp_customer_deliverables

{% docs fact_gp_customer_deliverables__customer_deliverable_id %}
Customer deliverable ID
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_type_id %}
foreign key reference to document type
{% enddocs %}

{% docs fact_gp_customer_deliverables__legal_entity_id %}
foreign key reference to legal entity
{% enddocs %}

{% docs fact_gp_customer_deliverables__cadence %}
Deliverable cadence one of MONTHLY, PER_CYCLE
{% enddocs %}

{% docs fact_gp_customer_deliverables__country_code %}
Country code (e.g US, CA, CN)
{% enddocs %}

{% docs fact_gp_customer_deliverables__days_after_approval %}
number of days after the approval date of the current cycle to deliver the document, null means delivery is part of payroll package
{% enddocs %}

{% docs fact_gp_customer_deliverables__delivery_method %}
Delivery method one of DEEL
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_description %}
A short description of this deliverable
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_name %}
Name of the deliverable
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_name_local %}
Name of the deliverable in local language
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_status %}
Document status one of STATUTORY, CUSTOM
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_type_description %}
Name of the deliverable in local language
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_type_label %}
Label of customer deliverable document type
{% enddocs %}

{% docs fact_gp_customer_deliverables__region_code %}
Region code (e.g NY, ON, CN-BJ)
{% enddocs %}

{% docs fact_gp_customer_deliverables__unique_key %}
Table PK
{% enddocs %}

{% docs fact_gp_customer_deliverables__customer_deliverable_created_at %}
Creation date of the deliverable. It identifies when the document for a specific country was created but do not identify when a specific entity created the document
{% enddocs %}

{% docs fact_gp_customer_deliverables__customer_deliverable_updated_at %}
Last update date of the deliverable
{% enddocs %}

{% docs fact_gp_customer_deliverables__entity_document_created_at %}
Date when the legal entity created the payroll document
{% enddocs %}

{% docs fact_gp_customer_deliverables__entity_document_updated_at %}
""
{% enddocs %}
