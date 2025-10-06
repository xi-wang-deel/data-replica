# stg_deel_eor_experience__termination_support_thread_messages

{% docs stg_deel_eor_experience__termination_support_thread_messages__consolidation_id %}
Set when consolidating messages to track which messages belong together
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__created_by_organization_id %}
Optional foreign key linking to the Organizations table
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__created_by_profile_id %}
Foreign key linking to the profile table
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__outgoing_sync_job_id %}
Optional string associated with the sync job ID for Zendesk
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__termination_flow_id %}
Reference to the termination flow this message is associated with
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__termination_support_thread_message_id %}
Primary key, unique identifier for each message
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__content %}
Content of the message, stores up to 64508 characters
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__is_created_by_deel %}
Boolean specifying if the message was created by a Deel user or through integration
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__created_by_name %}
Optional string, name of the creator when sync doesn’t include user details
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__created_by_type %}
Enum indicating if a user or an integration created the message
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__is_synced_to_zendesk %}
Boolean flag indicating if the message is synced with Zendesk
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__created_at %}
Timestamp when message was created
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__deleted_at %}
Timestamp when message was deleted
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__seen_at %}
Timestamp for when the API returned the message for the first time
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__sent_at %}
Timestamp when message was sent
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__sent_to_integration_at %}
Optional timestamp tracking when the message was synced to an integration
{% enddocs %}

{% docs stg_deel_eor_experience__termination_support_thread_messages__updated_at %}
Timestamp when message was updated
{% enddocs %}