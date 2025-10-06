## int_emails

{% docs int_emails__email_id %}
The unique identifier for every email.
{% enddocs %}

{% docs int_emails__email_contract_oid %}
OID for the contract associated with the email, if applicable.
{% enddocs %}

{% docs int_emails__user_id %}
User ID associated with the profile that received the email.
{% enddocs %}

{% docs int_emails__last_profile_id %}
Most recent profile ID associated with the email address.
{% enddocs %}

{% docs int_emails__last_organization_id %}
Organization ID associated with the latest profile linked to the email.
{% enddocs %}

{% docs int_emails__email_source %}
Source of the email, e.g. aws, hubspot or outreach.
{% enddocs %}

{% docs int_emails__email_address %}
Recipient’s email address.
{% enddocs %}

{% docs int_emails__email_domain %}
Domain extracted from the recipient's email address.
{% enddocs %}

{% docs int_emails__email_template_subject %}
The subject defined in the email template.
{% enddocs %}

{% docs int_emails__email_subject %}
The actual subject line used in the sent email.
{% enddocs %}

{% docs int_emails__profile_category %}
Latest category of the profile per email (e.g. client, worker).
{% enddocs %}

{% docs int_emails__profile_type %}
Latest profile type per email (e.g. contractor, client).
{% enddocs %}

{% docs int_emails__email_organization_name %}
Name of the organization associated with the email.
{% enddocs %}

{% docs int_emails__is_transactional %}
True if the email is considered transactional.
{% enddocs %}

{% docs int_emails__is_employee %}
True if the profile receiving the email is an employee.
{% enddocs %}

{% docs int_emails__is_recipient_deel %}
True if the email recipient has a Deel domain (deel.com or letsdeel.co).
{% enddocs %}

{% docs int_emails__has_sent %}
True if the email has been marked as sent.
{% enddocs %}

{% docs int_emails__has_delivered %}
True if the email was successfully delivered to the user.
{% enddocs %}

{% docs int_emails__has_opened %}
True if the user opened the email.
{% enddocs %}

{% docs int_emails__has_clicked %}
True if the user clicked a link in the email.
{% enddocs %}

{% docs int_emails__has_bounced %}
True if the email bounced.
{% enddocs %}

{% docs int_emails__has_rendered_failure %}
True if the email failed to render properly.
{% enddocs %}

{% docs int_emails__has_complaint %}
True if the user reported the email as spam or made a complaint.
{% enddocs %}

{% docs int_emails__email_sent_at %}
Timestamp when the email was sent.
{% enddocs %}

{% docs int_emails__email_delivered_at %}
Timestamp when the email was delivered to the user.
{% enddocs %}

{% docs int_emails__email_opened_at %}
Timestamp when the email was first opened.
{% enddocs %}

{% docs int_emails__email_clicked_at %}
Timestamp when the email was first clicked.
{% enddocs %}x

{% docs int_emails__email_bounced_at %}
Timestamp when the email bounced (failed delivery).
{% enddocs %}

{% docs int_emails__email_rendering_failure_at %}
Timestamp when the email failed to render correctly.
{% enddocs %}

{% docs int_emails__email_complaint_at %}
Timestamp when the user submitted a complaint about the email.
{% enddocs %}
