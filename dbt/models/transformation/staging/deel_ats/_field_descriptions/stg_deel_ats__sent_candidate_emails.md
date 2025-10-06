# stg_deel_ats__sent_candidate_emails

{% docs stg_deel_ats__sent_candidate_emails__sent_candidate_emails_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__candidate_id %}
Foreign key to candidates table
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__organization_id %}
Foreign key to organizations table
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__application_id %}
Foreign key to applications table
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__sent_by_hris_organization_user_id %}
FK to HrisOrganizationUser UUID
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__subject %}
Subject of the email
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__body %}
Body content of the email
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__sender_name %}
From field of email (“X Y” or “OrgZ Hiring Team”)
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__updated_at %}
Last update timestamp
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__sent_at %}
Timestamp when the email was sent
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__created_at %}
Creation timestamp
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__deleted_at %}
Timestamp when the record was soft deleted
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__recipient_bcc %}
Array of BCC recipients of the email
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__recipient_cc %}
Array of CC recipients of the email
{% enddocs %}

{% docs stg_deel_ats__sent_candidate_emails__recipient_to %}
Array of primary recipients of the email
{% enddocs %}
