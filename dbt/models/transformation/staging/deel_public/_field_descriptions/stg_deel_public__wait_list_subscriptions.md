# stg_deel_public__wait_list_subscriptions

{% docs deel_public__wait_list_subscriptions__wait_list_event_id %}
the id of the wait list event - every row is one answer of the wait list feature in the app
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__feature %}
which feature the event is for - mobility or mobility_waitlisted
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__profile_id %}
the profile_id which filled the form and answered the questions
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__created_at %}
the creation timestamp - when the form was submitted
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__question_1_visa_needed_country %}
the answer of the first question in the form - Which country do you need a visa for?
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__question_2_has_entity_in_country %}
the answer of the first question in the form - Do you already have an entity there?
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__question_3_number_of_people_for_visas %}
the answer of the first question in the form - Approximately how many employees do you need visas for?
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__data %}
semi-structured JSON data with the answers of all the questions
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__updated_at %}
the timestamp of updating the records - currently for this feature there is no updating of records, but the devs created it this way to be futureproof is the need arises.
{% enddocs %}