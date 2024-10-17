# stg_slack_deel__analytics_members

{% docs stg_slack_deel__analytics_members__unique_key %}
The unique key is built from the date and user id columns
{% enddocs %}

{% docs stg_slack_deel__analytics_members__slack_user_id %}
The canonical, organization-wide user ID this row concerns
{% enddocs %}

{% docs stg_slack_deel__analytics_members__slack_enterprise_id %}
Slack unique ID of the involved Enterprise organization
{% enddocs %}

{% docs stg_slack_deel__analytics_members__slack_team_id %}
The Slack ID for the team
{% enddocs %}

{% docs stg_slack_deel__analytics_members__work_email %}
The work email of the user
{% enddocs %}

{% docs stg_slack_deel__analytics_members__channel_messages_posted_count %}
Total messages posted by the user in private channels and public channels on the date, not including direct messages
{% enddocs %}

{% docs stg_slack_deel__analytics_members__files_added_count %}
Total files uploaded by the user on the date
{% enddocs %}

{% docs stg_slack_deel__analytics_members__messages_posted_count %}
Total messages posted by the user on the date to all message and conversation types, whether public, private, multi-person direct message, etc.
{% enddocs %}

{% docs stg_slack_deel__analytics_members__reactions_added_count %}
Total reactions added to any message type in any conversation type by the user on the date. Removing reactions is not included. This metric is not de-duplicated by message—if a user adds 3 different reactions to a single message, we will report 3 reactions
{% enddocs %}

{% docs stg_slack_deel__analytics_members__search_count %}
The number of searches this user performed in Slack on a given day
{% enddocs %}

{% docs stg_slack_deel__analytics_members__slack_calls_count %}
Total number of Slack calls made or joined on a given day, excluding any calls using third party software besides Slack calls
{% enddocs %}

{% docs stg_slack_deel__analytics_members__slack_huddles_count %}
Total number of Slack Huddles made or joined on a given day
{% enddocs %}

{% docs stg_slack_deel__analytics_members__total_calls_count %}
Total number of calls made or joined on a given day, including Huddles, Slack native calls and calls made using third party software besides Slack calls
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_active %}
User has posted a message or read at least one channel or direct message on the date
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_active_android %}
User has posted a message or read at least one channel or direct message on the date via the Slack Android App
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_active_apps %}
Returns true when this member has interacted with a Slack app or custom integration on the given day, or if such an app or integration has performed an action on the user's behalf, such as updating their custom status
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_active_desktop %}
User has posted a message or read at least one channel or direct message on the date via the Slack Desktop App
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_active_ios %}
User has posted a message or read at least one channel or direct message on the date via the Slack iOS App
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_active_slack_connect %}
Returns true when the member is considered active on Slack Connect, in that they've read or posted a message to a channel or direct message shared with at least one external workspace
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_active_workflows %}
Returns true when this member has interacted with at least one workflow on a given day
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_billable_seat %}
User is classified as a billable user (included in the bill) for invoiced customers on the the date. 
{% enddocs %}

{% docs stg_slack_deel__analytics_members__is_guest %}
User is classified as a guest (not a full workspace member) on the date
{% enddocs %}

{% docs stg_slack_deel__analytics_members__date %}
The date this row of data is representative of
{% enddocs %}

{% docs stg_slack_deel__analytics_members__user_claimed_at %}
The timestamp of the very first time the member signed in to any workspace within the grid organization
{% enddocs %}
