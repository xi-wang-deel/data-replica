# int_braze_emails

{% docs int_braze_emails__unique_key %}
Surrogate key for the table combining traffic_date | campaign_id | canvas_step_id
{% enddocs %}

{% docs int_braze_emails__campaign_channel %}
The channel type of the campaign. Set to `email` is this table.
{% enddocs %}

{% docs int_braze_emails__traffic_date %}
The date of the email event
{% enddocs %}

{% docs int_braze_emails__campaign_id %}
API ID of the campaign an event belongs to
{% enddocs %}

{% docs int_braze_emails__canvas_step_id %}
API ID of the canvas step an event belongs to. A canvas step can be thought of as a sub-action of a campaign
{% enddocs %} 

{% docs int_braze_emails__number_of_sends %}
Number of emails sent
{% enddocs %}

{% docs int_braze_emails__number_of_opens %}
Number of emails opened
{% enddocs %}

{% docs int_braze_email__unique_email_opens_in_campaign_all_time %}
Number of unique email opens over the course of a campaign. An open is only counted on a given day if it is the user's first open on that campaign.
{% enddocs %}

{% docs int_braze_emails__number_of_deliveries %}
Number of emails delivered
{% enddocs %}

{% docs int_braze_emails__number_of_clicks %}
Number of email clicks
{% enddocs %}

{% docs int_braze_email__unique_email_clicks_in_campaign_all_time %}
Number of unique email clicks over the course of a campaign. A click is only counted on a given day if it is the user's first click on that campaign.
{% enddocs %}

{% docs int_braze_emails__number_of_unsubscribes %}
Number of email unsubscribes
{% enddocs %}