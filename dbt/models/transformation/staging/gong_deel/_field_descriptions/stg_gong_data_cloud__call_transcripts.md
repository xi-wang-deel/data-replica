# stg_gong_data_cloud__call_transcripts

{% docs stg_gong_data_cloud__call_transcripts__conversation_key %}
The Gong key that is present in the majority of the tables and can be used to join the data together
{% enddocs %}

{% docs stg_gong_data_cloud__call_transcripts__workspace_id %}
We filter on a specific workspace id to make sure we exclude all recruitment calls and only pick up the sales calls
{% enddocs %}

{% docs stg_gong_data_cloud__call_transcripts__updated_at %}
Renamed from etl_modified_datetime as provided by Gong
{% enddocs %}

{% docs stg_gong_data_cloud__call_transcripts__transcript %}
The json object containing all call transcript details
{% enddocs %}
