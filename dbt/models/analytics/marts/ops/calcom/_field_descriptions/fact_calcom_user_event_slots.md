# fact_calcom_user_event_slots

{% docs fact_calcom_user_event_slots__is_booked %}
Boolean field meaning that the slot for a given event and user has been booked when true.
{% enddocs %}

{% docs fact_calcom_user_event_slots__is_slot_available %}
Boolean field meaning that the slot for a given event and user has not yet been booked when true (false for past or already booked slots).
{% enddocs %}

{% docs fact_calcom_user_event_slots__is_user_first_available_slot %}
Boolean field meaning that the slot is the next available slot for the user when true, false for past or booked slots.
{% enddocs %}

{% docs fact_calcom_user_event_slots__is_user_event_first_available_slot %}
Boolean field meaning that the slot is the next available slot for a given event and user when true, false for past or booked slots.
{% enddocs %}
