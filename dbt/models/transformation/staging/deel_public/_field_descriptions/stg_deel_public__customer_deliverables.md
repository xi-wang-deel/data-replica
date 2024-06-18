# stg_deel_public__customer_deliverables

{% docs stg_deel_public__customer_deliverables__customer_deliverable_id %}
Table PK
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__document_type_id %}
foreign key reference to document type
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__cadence %}
Deliverable cadence one of MONTHLY, PER_CYCLE
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__country_code %}
Country code (e.g US, CA, CN)
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__days_after_approval %}
number of days after the approval date of the current cycle to deliver the document, null means delivery is part of payroll package
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__delivery_method %}
Delivery method one of DEEL
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__description %}
A short description of this deliverable
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__document_status %}
Document status one of STATUTORY, CUSTOM
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__name %}
Name of the deliverable
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__name_locale %}
Name of the deliverable in local language
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__region_code %}
Region code (e.g NY, ON, CN-BJ)
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__created_at %}
Creation date of the deliverable. It identifies when the document for a specific country was created but do not identify when a specific entity created the document
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__updated_at %}
Last update date of the deliverable
{% enddocs %}

 # stg_deel_public__equipment_events

{% docs stg_deel_public__equipment_events__equipment_contract_id %}
Key to the equipment contracts table
{% enddocs %}

{% docs stg_deel_public__equipment_events__equipment_event_id %}
Unique key
{% enddocs %}

{% docs stg_deel_public__equipment_events__equipment_id %}
Id of the equipment
{% enddocs %}

{% docs stg_deel_public__equipment_events__equipment_usage_id %}
Equipment usage id
{% enddocs %}

{% docs stg_deel_public__equipment_events__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__equipment_events__requester_profile_id %}
Id of the requester profile
{% enddocs %}

{% docs stg_deel_public__equipment_events__type %}
Type of the event
{% enddocs %}

{% docs stg_deel_public__equipment_events__created_at %}
Timestamp when the event was created.
{% enddocs %}