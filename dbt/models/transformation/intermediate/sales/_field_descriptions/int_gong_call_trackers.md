# int_gong_call_trackers

{% docs int_gong_call_trackers__call_tracker_type %}
The type specified by Gong. Can be smart_tracker or keyword_tracker
{% enddocs %}

{% docs int_gong_call_trackers__call_tracker_name %}
The name of the tracker as specified by Gong. It is a collection of keywords grouped.
{% enddocs %}

{% docs int_gong_call_trackers__call_duration_minutes %}
Total call duration in minutes calculated from the start and end date
{% enddocs %}

{% docs int_gong_call_trackers__number_of_attendees %}
The total number of attendees on the call. Calculated by counting the distinct pariticipant names for each call. 
{% enddocs %}

{% docs int_gong_call_trackers__number_of_deel_attendees %}
The total number of attendees on the call. Calculated by counting the distinct pariticipant emails which contain deel.com. We remove all calls that are only deel attendees and only have 1 attendee. 
{% enddocs %}

