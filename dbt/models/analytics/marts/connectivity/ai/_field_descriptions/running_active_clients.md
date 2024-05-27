
# running_active_clients

{% docs running_active_clients %}
**Data Owner**: Kadir Senkaya, Marco Mong
**Model description**: This table returns one row per day on running 30, 14, 7 days of unique active clients.
{% enddocs %}

{% docs running_active_clients__running_30d_active_clients %}
The number of unique active clients in the last 30 days
{% enddocs %}

{% docs running_active_clients__running_14d_active_clients %}
The number of unique active clients in the last 14 days
{% enddocs %}

{% docs running_active_clients__running_7d_active_clients %}
The number of unique active clients in the last 7 days
{% enddocs %}

{% docs running_active_clients__window_start_date_30d %}
The initial date of the timeframe window used for counting active clients within the 30 days timeframe.
{% enddocs %}

{% docs running_active_clients__window_start_date_14d %}
The initial date of the timeframe window used for counting active clients within the 14 days timeframe.
{% enddocs %}

{% docs running_active_clients__window_start_date_7d %}
The initial date of the timeframe window used for counting active clients within the 7 days timeframe.
{% enddocs %}

{% docs running_active_clients__window_end_date %}
The last date of the timeframe window used for counting active clients within the 30/14/7 days timeframe.
{% enddocs %}

{% docs running_active_clients__running_30d_insights_enabled_active_clients %}
The number of unique insight enabled active clients in the last 30 days. Note that we assumed all orgs which enabled insights before 2024 Feb at their created timestamp or insights initial timestamp, whichever is later.
{% enddocs %}

{% docs running_active_clients__running_14d_insights_enabled_active_clients %}
The number of unique insight enabled active clients in the last 14 days. Note that we assumed all orgs which enabled insights before 2024 Feb at their created timestamp or insights initial timestamp, whichever is later.
{% enddocs %}

{% docs running_active_clients__running_7d_insights_enabled_active_clients %}
The number of unique insight enabled active clients in the last 7 days. Note that we assumed all orgs which enabled insights before 2024 Feb at their created timestamp or insights initial timestamp, whichever is later.
{% enddocs %}
