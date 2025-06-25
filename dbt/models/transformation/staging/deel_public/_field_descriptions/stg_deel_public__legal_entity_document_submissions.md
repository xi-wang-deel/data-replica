# stg_deel_public__legal_entity_document_submissions
{% docs stg_deel_public__legal_entity_document_submissions__legal_entity_document_submissions_id %}
unique key
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__legal_entity_id %}
reference to the legalentity model
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__legal_entity_document_submissions_oid %}
system public id
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__legal_entity_document_requirement_id %}
reference to the legal entity document requirement entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__parent_legal_entity_document_submission_id %}
indicates the relation of a previous submission. reference to the itself.
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__reviewed_by_user_id %}
who last reviewed the document. reference to the user model.
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__submitted_by_profile_id %}
who submitted the document. reference to the profile model.
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__rejection_reason %}
reason of rejected status
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__status %}
indicates the status of the submission
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__source %}
indicates how the submission was uploaded to the platform
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__submission_reason %}
reason why documents were (re)submitted
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__archived_at %}
when the document was archived
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__created_at %}
when entry was created
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__reviewed_at %}
when the document was reviewed
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__updated_at %}
when was the last update of the entry
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__ai_review_result %}
AI response from FirstWork
{% enddocs %}