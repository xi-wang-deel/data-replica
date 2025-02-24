# int_braze_performance

{% docs braze_performance__unique_key %}
Unique key of int_braze_performance & braze_performance. Surrogate key combining traffic_date | campaign_id | canvas_step_id.
{% enddocs %}

{% docs braze_performance__traffic_date %}
The date of the email or banner event
{% enddocs %}

{% docs braze_performance__campaign_channel %}
The channel type of the campaign. e.g. `email`, `banner`
{% enddocs %}

{% docs braze_performance__campaign_id %}
API ID of the campaign an event belongs to
{% enddocs %} 

{% docs braze_performance__canvas_step_id %}
API ID of the canvas step an event belongs to. A canvas step can be thought of as a sub-action of a campaign
{% enddocs %}

{% docs braze_performance__minimum_campaign_traffic_date %}
The first send date associated with a campaign.
{% enddocs %} 

{% docs braze_performance__email_sends %}
Number of email sends
{% enddocs %}

{% docs braze_performance__email_delivered %}
Number of email deliveries
{% enddocs %}

{% docs braze_performance__email_opens %}
Number of email opens
{% enddocs %}

{% docs braze_performance__email_clicks %}
Number of email clicks
{% enddocs %}

{% docs braze_performance__email_unsubscribes %}
Number of email unsubscribes
{% enddocs %}

{% docs braze_performance__banner_sends %}
Number of banner sends
{% enddocs %}

{% docs braze_performance__banner_impressions %}
Number of banner impressions
{% enddocs %}

{% docs braze_performance__unique_banner_impressions_in_campaign_all_time %}
Number of unique banner impressions over the course of a campaign. An impression is only counted on a given day if it is the user's first impression on that campaign.
{% enddocs %}

{% docs braze_performance__banner_total_clicks %}
Number of banner total clicks
{% enddocs %}

{% docs braze_performance__unique_banner_clicks_in_campaign_all_time %}
Number of unique banner clicks over the course of a campaign. A click is only counted on a given day if it is the user's first click on that campaign.
{% enddocs %}

{% docs braze_performance__banner_dismissals %}
Number of banner dismissals
{% enddocs %}

{% docs braze_performance__is_canvas %}
Flag to identify whether a campaign or a canvas
{% enddocs %}