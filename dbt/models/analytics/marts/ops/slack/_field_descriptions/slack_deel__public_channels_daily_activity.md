# slack_deel__public_channels_daily_activity.md

{% docs slack_deel__api_public_channels_daily_activity__is_cs_support_channel %}
Indicates whether the Slack channel is a Customer Support (CS) channel. A channel is considered a CS support channel if its name starts with 'cs-' and ends with '-deel'.
{% enddocs %}

{% docs slack_deel__api_public_channels_daily_activity__was_active_on_this_day %}
This field indicates whether a public channel was active on a specific day. The value is determined by checking the number of messages posted in the channel on that day. If no messages were posted, the channel is flagged as inactive ('No'); otherwise, it is marked as active ('Yes').
{% enddocs %}

{% docs slack_deel__api_public_channels_daily_activity__was_active_last_30_days %}
This field indicates whether a public channel was active for in the last 30-day period, including the current day. If the channel was inactive for all 30 days, it is flagged as inactive for the period ('No'); otherwise, if at least one day had messages it is marked as active ('Yes').
{% enddocs %}

