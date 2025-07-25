# stg_gong_data_cloud__calls

{% docs stg_gong_data_cloud__calls__owner_id %}
The owner of the call as provided by Gong. This is not necessarily the primary speaker on the call as the call can be set up by someone and run by another
{% enddocs %}

{% docs stg_gong_data_cloud__calls__workspace_id %}
We filter on a specific workspace id to make sure we exclude all recruitment calls and only pick up the sales calls
{% enddocs %}

{% docs stg_gong_data_cloud__calls__conversation_key %}
The Gong key that is present in the majority of the tables and can be used to join the data together
{% enddocs %}

{% docs stg_gong_data_cloud__calls__status %}
We only bring in completed calls
{% enddocs %}

{% docs stg_gong_data_cloud__calls__title %}
Title or subject of the meeting
{% enddocs %}

{% docs stg_gong_data_cloud__calls__call_start_date %}
The start date of the call as provided by Gong
{% enddocs %}

{% docs stg_gong_data_cloud__calls__updated_at %}
Renamed from etl_modified_datetime as provided by Gong
{% enddocs %}

{% docs stg_gong_data_cloud__calls__call_spotlight_brief %}
Summary of the call created by the Gong AI
{% enddocs %}

{% docs stg_gong_data_cloud__calls__call_spotlight_key_points %}
Key points from the call created by Gong AI
{% enddocs %}

{% docs stg_gong_data_cloud__calls__call_spotlight_next_steps %}
Next Steps from the call created by Gong AI
{% enddocs %}
