# stg_salesforce_deel_events / stg_salesforce_deel_tasks

{% docs stg_salesforce_deel_activities__activity_id %}
Identifier for an event or a task
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_owner_id %}
User ID of the Deel user performing an activity
{% enddocs %}

{% docs stg_salesforce_deel_activities__account_id %}
The account an activity relates to
{% enddocs %}

{% docs stg_salesforce_deel_activities__who_id %}
For Salesforce events and tasks, internally "who_id" refers to the lead or contact that the activity relates to (e.g.
the external user that received a phone call or email). This matches lead_id or contact_id (can be either) in the 
respective tables
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_creator_id %}
User ID of the creator of the activity
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_category %}
'Event' or 'Task'
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_sub_category %}
Confusingly called sub_type in Salesforce, but really a superset of task/event types:
- ListEmail
- Call
- Email
- Task
- Event
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_type %}
A specific type of event or task, subtype of activity_sub_category
{% enddocs %}

{% docs stg_salesforce_deel_activities__meeting_type %}
A specific type of meeting, can be used to filter out personal ones. meeting_type_cp_c in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_activities__inbound_product_interest %}
Product interest that relates to the task/event
{% enddocs %}

{% docs stg_salesforce_deel_activities__response_status %}
The contact's response to an event invite:
- Declined
- NotResponded
- Accepted
- Maybe 
{% enddocs %}
- 
{% docs stg_salesforce_deel_activities__task_type_details %}
Details about what the task was about, task_type_details_c on Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_activities__call_duration_in_seconds %}
The duration of a call in seconds
{% enddocs %}

{% docs stg_salesforce_deel_activities__is_more_than_three_mins %}
True if call_duration_in_seconds is higher than 180
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_date %}
The date when the activity happened. Note: for Events, this is the date of the created_at timestamp, but the Task 
object has its own field (also called activity_date) which is used here, and can deviate from created_at  
{% enddocs %}

{% docs stg_salesforce_deel_activities__created_at %}
The time when the activity was created
{% enddocs %}

{% docs stg_salesforce_deel_activities__completed_at %}
The time when the activity ended
{% enddocs %}

{% docs stg_salesforce_deel_activities__last_modified_at %}
The time when the activity was last modified on Salesforce
{% enddocs %}
