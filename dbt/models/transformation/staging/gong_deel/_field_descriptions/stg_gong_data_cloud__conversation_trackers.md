# stg_gong_data_cloud__conversation_trackers

{% docs stg_gong_data_cloud__conversation_trackers__tracker_id %}
The id of a speciifc tracker. Each tracker contains 1 or more keywords
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_trackers__conversation_key %}
The Gong key that is present in the majority of the tables and can be used to join the data together
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_trackers__workspace_id %}
We filter in int_gong_calls on a specific workspace id to make sure we exclude all recruitment calls and only pick up the sales calls
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_trackers__tracker_count %}
The number of mentions on that tracker
{% enddocs %}

{% docs stg_gong_data_cloud__conversation_trackers__updated_at %}
Renamed from etl_modified_datetime as provided by Gong
{% enddocs %}
