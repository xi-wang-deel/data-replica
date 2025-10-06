# stg_api_calcom_deel__bookings_v2

{% docs stg_api_calcom_deel__bookings_v2__booking_id %}
The unique identifier for each booking record.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__booking_uid %}
The universal unique identifier of the booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__event_id %}
The identifier that links the booking to a specific event.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__event_type_slug %}
The slug identifier for the event type, typically used in URLs and for routing.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__calcom_user_id %}
The identifier of the user who made the booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__recurring_booking_id %}
A unique identifier for recurring bookings. If part of a series, this is that series’ ID.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__ics_user_id %}
A unique identifier used in the ICS calendar format for the user's calendar.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__title %}
The title or name of the event or booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__additional_notes %}
A text description or notes associated with the booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__status %}
The current status of the booking (e.g., confirmed, canceled, pending).
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__cancellation_reason %}
The reason provided when a booking is cancelled.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__cancelled_by_email %}
The email address of the user who cancelled the booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__rescheduled_by_email %}
The email address of the user who rescheduled the booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__reschedule_reason %}
The reason provided when a booking is rescheduled.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__booking_host_email %}
The email address of the person hosting the booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__booking_host_name %}
The name of the person hosting the booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__location %}
The location of the booking (e.g., meeting room or physical address).
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__location_details %}
Specific details of the location, such as a meeting URL or phone number.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__salesforce_opportunity_id %}
The Salesforce Opportunity ID associated with the booking, if applicable.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__problem_statement %}
This field captures the core issue or user challenge that the booking is intended to address. It reflects the primary reason a user is scheduling a meeting, often related to support, onboarding, or a specific product concern.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__expected_outcome %}
This field describes what the user hopes to achieve or resolve through the meeting. It provides context on user intent and helps assess whether the meeting objectives align with the problem statement.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__booking_team_name %}
The name of the team assigned to the call invite in the booking (currently always null in V2).
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__duration %}
The duration of the booking in minutes.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__is_host_absent %}
A boolean flag indicating whether the host was marked absent from the meeting.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__is_attendee_absent %}
A boolean flag indicating whether the attendee was marked absent from the meeting.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__created_at %}
The timestamp when the booking was originally submitted.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__started_at %}
The date and time when the event is scheduled to start.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__ended_at %}
The date and time when the event is scheduled to end.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__updated_at %}
The timestamp when the booking was last updated.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__rescheduled_from_booking_id %}
The ID of the original booking when this one is the result of a reschedule.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__attendees %}
A list or count of individuals who will attend the event.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__guest_list %}
A list of additional guests invited to the booking but not listed as primary attendees.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__user %}
Details about the user who made the booking (e.g., name, contact info).
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__responses %}
Additional responses and fields collected during the booking process.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__metadata %}
Extra metadata associated with the booking.
{% enddocs %}

{% docs stg_api_calcom_deel__bookings_v2__booking_rating %}
Feedback or rating provided for the booking.
{% enddocs %}

