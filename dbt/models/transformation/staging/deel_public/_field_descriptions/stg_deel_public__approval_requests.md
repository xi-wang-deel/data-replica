# stg_deel_public__approval_requests

{% docs stg_deel_public__approval_requests__approval_policy_id %}
The ID of the approval policy associated with the request
{% enddocs %}

{% docs stg_deel_public__approval_requests__approval_request_id %}
The primary key of the approval request. This is a unique identifier for each approval request
{% enddocs %}

{% docs stg_deel_public__approval_requests__external_id %}
The external ID of the approval request
{% enddocs %}

{% docs stg_deel_public__approval_requests__public_id %}
The public ID of the approval request, represented as a UUID
{% enddocs %}

{% docs stg_deel_public__approval_requests__requester_hris_profile_id %}
The HRIS profile ID of the requester
{% enddocs %}

{% docs stg_deel_public__approval_requests__requester_profile_id %}
The profile ID of the requester
{% enddocs %}

{% docs stg_deel_public__approval_requests__subject_hris_profile_id %}
The HRIS profile ID of the subject
{% enddocs %}

{% docs stg_deel_public__approval_requests__subject_profile_id %}
The profile ID of the subject
{% enddocs %}

{% docs stg_deel_public__approval_requests__domain %}
The domain of the request, defined as a user-defined type
{% enddocs %}

{% docs stg_deel_public__approval_requests__is_resolution_event_acked %}
Indicates whether the resolution event has been acknowledged
{% enddocs %}

{% docs stg_deel_public__approval_requests__request_details %}
An array of objects that contain the details of the request
{% enddocs %}

{% docs stg_deel_public__approval_requests__request_status %}
The status of the request, defined as a user-defined type
{% enddocs %}

{% docs stg_deel_public__approval_requests__requester_message %}
An additional message that the requester can add to the request
{% enddocs %}

{% docs stg_deel_public__approval_requests__should_skip_events %}
Indicates whether the events should be skipped for this request, overriding the approval policy setting
{% enddocs %}

{% docs stg_deel_public__approval_requests__should_skip_notifications %}
Indicates whether the notification should be skipped for this request, overriding the approval policy setting
{% enddocs %}

{% docs stg_deel_public__approval_requests__requested_at %}
The date and time when the request was created, in timestamp with time zone format
{% enddocs %}

{% docs stg_deel_public__approval_requests__resolution_event_last_sent_at %}
The date and time when the resolution event was last sent, in timestamp with time zone format
{% enddocs %}

{% docs stg_deel_public__approval_requests__updated_at %}
The date and time when the request was last updated, in timestamp with time zone format
{% enddocs %}