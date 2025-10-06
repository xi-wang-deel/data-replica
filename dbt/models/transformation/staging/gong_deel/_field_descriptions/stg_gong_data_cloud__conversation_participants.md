# stg_gong_data_cloud__conversation_participants

{% docs stg_gong_data_cloud__conversation_participants__conversation_key %}
The Gong key that is present in the majority of the tables and can be used to join the data together
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_participants__speaker_id %}
The Gong id of the speaker. This can either be a deel user or someone external
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_participants__user_id %}
The gong user id. If there is a gong user id this implies the speaker is a deel employee (but not all deel employees have a gong user id - better to use email address if wanting to look at just the deel speakers)
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_participants__participant_email %}
Teh email address of the speaker involved in the call. This can be blank for external speakers if the information isnt captured. This is used to calculate the number of deel attendees on the call
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_participants__participant_name %}
The name of the speaker involved in the call. This isnt blank as, even if hte actual name isnt captured, there will be somehting generic e.g. Caller 1. This field is used to calculate the number of total attendees on the call 
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_participants__participant_type %}
Invitee, attendee, optional etc. We will filter for attendee only downstream
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_participants__invitee_status %}
declined, none, tentative, accepted
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_participants__updated_at %}
Renamed from etl_modified_datetime as provided by Gong
{% enddocs %}
