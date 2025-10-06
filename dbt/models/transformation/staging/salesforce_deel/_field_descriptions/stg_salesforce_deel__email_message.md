# stg_salesforce_deel__email_message

{% docs stg_salesforce_deel__email_message__email_message_id %}
EmailMessage record’s unique Salesforce ID (primary key).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__email_template_id %}
Lookup to the EmailTemplate used for the message, if applicable.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__thread_identifier %}
Identifier tracking email threading (used in Email-to-Case threading).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__attachment_ids %}
IDs of attachment records (files/content) linked to this email.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__action_cadence_step_tracker_id %}
Custom or tracking field—likely tracks automation cadence step events.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__client_thread_identifier %}
Additional client-side threading identifier for correlating email threads.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__last_modified_by_id %}
User ID of the last person to modify this email message record.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__message_identifier %}
The Message-ID from email headers—used to relate replies in threading.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__parent_id %}
The primary related record (e.g. Case) to which this email belongs.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__from_id %}
User ID of the sender, if they are a Salesforce User.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__validated_from_address %}
Verified “From” email address (validation via org-owned domains).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__related_to_id %}
Polymorphic lookup to the record (Account, Opportunity, Case, etc.) this email is related to.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__lf_ext_message_id_c %}
Custom external ID—often holds external system’s message ID for matching.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__created_by_id %}
User ID who created the message record.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__activity_id %}
References the Task-like activity record tied to this email (when using Enhanced Email).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__reply_to_email_message_id %}
References the EmailMessage to which this is a direct reply.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__text_body %}
Text-only version of the email content.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__bcc_address %}
Bcc recipients' addresses as a string.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__sentiment %}ici
Custom field indicating sentiment analysis result (e.g. positive/negative).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__automation_type %}
Custom field denoting how the email was generated (e.g. manual, triggered).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__email_participants %}
Custom aggregated list of participants (To/Cc/Bcc) or related roles.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__related_to_object_c %}
Custom metadata about the “Related To” object type.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__from_name %}
Name of the sender as captured from the email header.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__from_address %}
Sender’s email address.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__cc_address %}
Cc recipients' addresses as a string.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__to_address %}
To recipients' addresses as a string.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__urgency_c %}
Custom field indicating email priority (e.g. high, normal, low).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__source_system %}
Custom field denoting originating system (e.g. Salesforce, external).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__html_body %}
HTML version of the email content.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__subject %}
Email subject line.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__intent_c %}
Custom field tagging intent (e.g. inquiry, follow-up, reply).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__name %}
Auto-generated Name, typically first 255 characters of subject or “[No Subject]” :contentReference[oaicite:0]{index=0}.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__status %}
Picklist representing email status: Draft, Sent, etc.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__headers %}
Raw email headers (e.g. Received, In-Reply-To, References).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__source %}
Indicates source of email (e.g. API, UI, Email-to-Case).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__is_externally_visible %}
Flag indicating whether recipients outside the org can see the record.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__is_tracked %}
True if Email Tracking (opens/clicks) was enabled for this outgoing email :contentReference[oaicite:1]{index=1}.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__is_opened %}
True if recipient opened the email (tracked).
{% enddocs %}

{% docs stg_salesforce_deel__email_message___fivetran_deleted %}
Custom marker indicating deletion via Fivetran process.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__is_bounced %}
True if the email bounced back.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__email_answered_c %}
Custom flag indicating email has been marked as answered.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__is_client_managed %}
True if the record is flagged as client-managed, allowing updates despite sent status :contentReference[oaicite:2]{index=2}.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__is_deleted %}
True if the email message record has been deleted (soft-deleted).
{% enddocs %}

{% docs stg_salesforce_deel__email_message__has_attachment %}
True if any attachments are associated.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__warrants_a_reply_c %}
Custom field marking that the email should be replied to.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__incoming %}
Boolean indicating if the email was received (true) or sent (false) :contentReference[oaicite:3]{index=3}.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__delayed_response_c %}
Custom field capturing if the reply was delayed per cadence.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__response_date_c %}
Custom field representing when a response was sent.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__system_modstamp %}
Timestamp of last system modification.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__created_date %}
Date/time when the email message was created in Salesforce.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__message_date %}
Date/time when the email was sent.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__last_modified_date %}
Date/time of last update to the record.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__last_opened_date %}
Date/time when recipient first opened the email.
{% enddocs %}

{% docs stg_salesforce_deel__email_message___fivetran_synced %}
Custom flag indicating successful sync to data warehouse.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__expected_response_date_c %}
Custom field estimating when a response is expected.
{% enddocs %}

{% docs stg_salesforce_deel__email_message__first_opened_date %}
Date/time when email was opened for the first time.
{% enddocs %}