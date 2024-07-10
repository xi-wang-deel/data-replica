# int_approval_requests

{% docs int_approval_requests__approval_policy_id %}
The primary key of the approval policy
{% enddocs %}

{% docs int_approval_requests__approval_request_id %}
The primary key of the approval request. This is a unique identifier for each approval request
{% enddocs %}

{% docs int_approval_requests__external_id %}
The external ID of the approval request
{% enddocs %}

{% docs int_approval_requests__organization_id %}
The ID of the organization to which the approval policy belongs
{% enddocs %}

{% docs int_approval_requests__public_id %}
The public ID of the approval policy, represented as a UUID
{% enddocs %}

{% docs int_approval_requests__requester_hris_profile_id %}
The HRIS profile ID of the requester
{% enddocs %}

{% docs int_approval_requests__requester_profile_id %}
The profile ID of the requester
{% enddocs %}

{% docs int_approval_requests__subject_hris_profile_id %}
The HRIS profile ID of the subject
{% enddocs %}

{% docs int_approval_requests__subject_profile_id %}
The profile ID of the subject
{% enddocs %}

{% docs int_approval_requests__approval_policy_description %}
A description of the approval policy
{% enddocs %}

{% docs int_approval_requests__approval_policy_domain %}
The domain of the approval policy, defined as a user-defined type
{% enddocs %}

{% docs int_approval_requests__approval_policy_name %}
The name of the approval policy
{% enddocs %}

{% docs int_approval_requests__policy_created_by %}
The ID of the user who created the approval policy
{% enddocs %}

{% docs int_approval_requests__domain %}
The domain of the request, defined as a user-defined type
{% enddocs %}

{% docs int_approval_requests__policy_has_notification %}
Indicates whether the policy has notifications
{% enddocs %}

{% docs int_approval_requests__policy_has_reminder %}
Indicates whether the policy has reminders
{% enddocs %}

{% docs int_approval_requests__is_approval_policy_modified %}
Indicates if the approval policy has been modified
{% enddocs %}

{% docs int_approval_requests__is_policy_deletable %}
A boolean indicating whether the approval policy is deletable
{% enddocs %}

{% docs int_approval_requests__is_policy_editable %}
A boolean indicating whether the approval policy is editable
{% enddocs %}

{% docs int_approval_requests__is_resolution_event_acked %}
Indicates whether the resolution event has been acknowledged
{% enddocs %}

{% docs int_approval_requests__policy_modified_by %}
The ID of the user who last modified the approval policy
{% enddocs %}

{% docs int_approval_requests__notification_types %}
The types of notifications associated with the approval policy
{% enddocs %}

{% docs int_approval_requests__policy_reminder %}
The number of days after assignment that the reminder is sent
{% enddocs %}

{% docs int_approval_requests__request_details %}
An array of objects that contain the details of the request
{% enddocs %}

{% docs int_approval_requests__request_status %}
The status of the request, defined as a user-defined type
{% enddocs %}

{% docs int_approval_requests__requester_message %}
An additional message that the requester can add to the request
{% enddocs %}

{% docs int_approval_requests__should_skip_events %}
Indicates whether the events should be skipped for this request, overriding the approval policy setting
{% enddocs %}

{% docs int_approval_requests__should_skip_notifications %}
Indicates whether the notification should be skipped for this request, overriding the approval policy setting
{% enddocs %}

{% docs int_approval_requests__policy_created_at %}
The timestamp with time zone indicating when the policy was created
{% enddocs %}

{% docs int_approval_requests__policy_modified_at %}
The timestamp with time zone indicating when the policy was last modified
{% enddocs %}

{% docs int_approval_requests__request_requested_at %}
The date and time when the request was created, in timestamp with time zone format
{% enddocs %}

{% docs int_approval_requests__resolution_event_last_sent_at %}
The date and time when the resolution event was last sent, in timestamp with time zone format
{% enddocs %}

{% docs int_approval_requests__request_updated_at %}
The date and time when the request was last updated, in timestamp with time zone format
{% enddocs %}