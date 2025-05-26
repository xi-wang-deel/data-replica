# int_braze_banners

{% docs int_braze_banners__unique_key %}
Surrogate key for the table combining traffic_date | campaign_id | canvas_step_id
{% enddocs %}

{% docs int_braze_banners__campaign_channel %}
The channel type of the campaign. Set to `banner` is this table.
{% enddocs %}

{% docs int_braze_banners__traffic_date %}
The date of the banner event
{% enddocs %}

{% docs int_braze_banners__campaign_id %}
API ID of the campaign an event belongs to
{% enddocs %}

{% docs int_braze_banners__canvas_step_id %}
API ID of the canvas step an event belongs to. A canvas step can be thought of as a sub-action of a campaign
{% enddocs %} 

{% docs int_braze_banners__number_of_sends %}
Number of banner sends
{% enddocs %}

{% docs int_braze_banners__number_of_impressions %}
Number of banner impressions
{% enddocs %}

{% docs int_braze_banners__unique_banner_impressions_in_campaign_all_time %}
Number of unique banner impressions over the course of a campaign. An impression is only counted on a given day if it is the user's first impression on that campaign.
{% enddocs %}

{% docs int_braze_banners__number_of_dismisses %}
Number of banner dismisses
{% enddocs %}

{% docs int_braze_banners__number_of_clicks %}
Number of banner clicks
{% enddocs %}

{% docs int_braze_banners__unique_banner_clicks_in_campaign_all_time %}
Number of unique banner clicks over the course of a campaign. A click is only counted on a given day if it is the user's first click on that campaign.
{% enddocs %}

{% docs int_braze_banners__unique_banner_sends_in_campaign_all_time %}
Number of unique banner sends over the course of a campaign. A send is only counted on a given day if it is the user's first send on that campaign.
{% enddocs %}
