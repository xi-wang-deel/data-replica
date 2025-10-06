# int_calcom_bookings

{% docs int_calcom_bookings__zendesk_ticket_id %}
The identifier for the related Zendesk ticket, if applicable.
{% enddocs %}

{% docs int_calcom_bookings__requestor_email_address %}
The email of the individual who requested/booked the event.
{% enddocs %}

{% docs int_calcom_bookings__guests_email_list %}
A list of emails of the individuals who will be attending the event together with requestor themself.
{% enddocs %}

{% docs int_calcom_bookings__attendees_email_list %}
A list of emails of the individuals who will be attending the event.
{% enddocs %}

{% docs int_calcom_bookings__attendees_name_list %}
A list of names of the individuals who will be attending the event.
{% enddocs %}

{% docs int_calcom_bookings__duration_in_seconds %}
The duration of the booking calculated in seconds from start to end time.
{% enddocs %}

{% docs int_calcom_bookings__detailed_status %}
Enhanced status that differentiates between truly cancelled bookings and rescheduled bookings. When status='cancelled' but rescheduled_by_email is present, this field shows 'rescheduled' instead of 'cancelled'. This provides a clearer view of booking outcomes.
{% enddocs %}

{% docs int_calcom_bookings__cancellation_category %}
Categorized cancellation reasons based on common patterns: Spam, Test/Internal, Rescheduling, Issue Resolved, Booking Error, Emergency/Urgent, No Show, or Other Reason.
{% enddocs %}

{% docs int_calcom_bookings__cancelled_by_role %}
Indicates whether the booking was cancelled by the Host, Guest, or Unknown (when cancelled_by_email is null but status is cancelled).
{% enddocs %}

{% docs int_calcom_bookings__rescheduled_by_role %}
Indicates whether the booking was rescheduled by the Host or Guest based on email comparison with booking_host_email.
{% enddocs %}

{% docs int_calcom_bookings__booking_date %}
The date when the booking was originally created.
{% enddocs %}

{% docs int_calcom_bookings__meeting_date %}
The date when the meeting was scheduled to occur.
{% enddocs %}

{% docs int_calcom_bookings__meeting_hour %}
The hour of the day (0-23) when the meeting was scheduled to start.
{% enddocs %}

{% docs int_calcom_bookings__meeting_day_of_week %}
The day of the week (0=Sunday, 6=Saturday) when the meeting was scheduled.
{% enddocs %}

{% docs int_calcom_bookings__meeting_day_type %}
Categorizes meetings as occurring on 'Weekend' or 'Weekday'.
{% enddocs %}

{% docs int_calcom_bookings__booking_lead_time_days %}
The number of days between when the booking was created and when the meeting was scheduled to occur.
{% enddocs %}

{% docs int_calcom_bookings__booking_lead_time_category %}
Categorized lead time: Same Day, 1 Day, 2-7 Days, 1-2 Weeks, or 2+ Weeks.
{% enddocs %}

{% docs int_calcom_bookings__booking_lead_time_minutes %}
The number of minutes between when the booking was created and when the meeting was scheduled to occur.
{% enddocs %}

{% docs int_calcom_bookings__is_cancelled %}
Boolean flag indicating whether the booking is truly cancelled (status='cancelled' AND rescheduled_by_email is null).
{% enddocs %}

{% docs int_calcom_bookings__is_rescheduled_booking %}
Boolean flag indicating whether this booking is the result of a reschedule (has a rescheduled_from_u_id).
{% enddocs %}

{% docs int_calcom_bookings__is_rescheduled %}
Boolean flag indicating whether this booking was rescheduled (has rescheduled_by_email).
{% enddocs %}

{% docs int_calcom_bookings__is_cancelled_by_host %}
Boolean flag indicating whether the booking was cancelled by the host.
{% enddocs %}

{% docs int_calcom_bookings__is_cancelled_by_guest %}
Boolean flag indicating whether the booking was cancelled by a guest (not the host).
{% enddocs %}

{% docs int_calcom_bookings__is_rescheduled_by_host %}
Boolean flag indicating whether the booking was rescheduled by the host.
{% enddocs %}

{% docs int_calcom_bookings__is_rescheduled_by_guest %}
Boolean flag indicating whether the booking was rescheduled by a guest (not the host).
{% enddocs %}

{% docs int_calcom_bookings__has_zendesk_ticket %}
Boolean flag indicating whether the booking is associated with a Zendesk ticket.
{% enddocs %}

{% docs int_calcom_bookings__has_salesforce_opportunity %}
Boolean flag indicating whether the booking is associated with a Salesforce opportunity.
{% enddocs %}

{% docs int_calcom_bookings__has_cancellation_reason %}
Boolean flag indicating whether a cancellation reason was provided when the booking was cancelled.
{% enddocs %}

{% docs int_calcom_bookings__is_same_day_booking %}
Boolean flag indicating whether the booking was created and scheduled for the same day.
{% enddocs %}

{% docs int_calcom_bookings__is_weekend_meeting %}
Boolean flag indicating whether the meeting was scheduled for a weekend (Saturday or Sunday).
{% enddocs %}
