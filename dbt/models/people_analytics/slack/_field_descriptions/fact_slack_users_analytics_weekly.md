# fact_slack_users_analytics_weekly

{% docs fact_slack_users_analytics_weekly__unique_key %}
The unique key is built from the week and user id columns
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__week %}
The first day of the week related to the row
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_channel_msg %}
Total messages posted by the user in private channels and public channels in the week, not including direct messages
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_files_sent %}
Total files uploaded by the user in the week
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_messages_sent %}
Total messages posted by the user in the week to all message and conversation types, whether public, private, multi-person direct message, etc.
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_reactions %}
Total reactions added to any message type in any conversation type by the user in the week. Removing reactions is not included. This metric is not de-duplicated by message—if a user adds 3 different reactions to a single message, we will report 3 reactions
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_searches %}
The number of searches this user performed in Slack in the week
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_slack_calls %}
Total number of Slack calls made or joined in the week, excluding any calls using third party software besides Slack calls
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_huddles %}
Total number of Slack Huddles made or joined in the week
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_calls_count %}
Total number of calls made or joined in the week, including Huddles, Slack native calls and calls made using third party software besides Slack calls
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__total_active_days %}
The count of how many days the user has posted a message or read at least one channel or direct message in the week
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__has_used_android %}
Boolean to indicate if user has posted a message or read at least one channel or direct message in the week via the Slack Android App
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__has_used_apps %}
Returns true when this member has interacted with a Slack app or custom integration in the week, or if such an app or integration has performed an action on the user's behalf, such as updating their custom status
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__has_used_desktop %}
Boolean to indicate if user has posted a message or read at least one channel or direct message in the week via the Slack Desktop App
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__has_used_ios %}
Boolean to indicate if user has posted a message or read at least one channel or direct message in the week via the Slack iOS App
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__has_used_slack_connect %}
Returns true when the member is considered active on Slack Connect, in that they've read or posted a message to a channel or direct message shared with at least one external workspace in the week
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__has_used_workflows %}
Returns true when this member has interacted with at least one workflow in the week
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__was_billable_seat %}
User is classified as a billable user (included in the bill) for invoiced customers in the weel. 
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__was_guest %}
User is classified as a guest (not a full workspace member) in the week
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__avg_daily_messages %}
The number of total messages sent in the week divided by the total active days in that week
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__was_never_claimed %}
If the user has never signed in to any workspace within the grid organization
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__user_claimed_at %}
The timestamp of the very first time the member signed in to any workspace within the grid organization
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__original_email %}
The first e-mail that user used to log in Slack
{% enddocs %}

{% docs fact_slack_users_analytics_weekly__current_email %}
The current e-mail that user uses to log in Slack
{% enddocs %}
