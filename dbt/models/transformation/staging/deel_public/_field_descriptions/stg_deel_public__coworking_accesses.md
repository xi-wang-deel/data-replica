# stg_deel_public__coworking_accesses

{% docs stg_deel_public__coworking_accesses__coworking_accesses_id %}
Unique of a unique coworking subscription. This is the primary key of this table
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__jira_ticket_id %}
Identifier of the jira ticket where this subscription was requested. Will
always be null when it's a new subscription but will be filled once the subscription is
active or was active in the past
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__contract_id %}
Contract ID attached to a given coworking subscription
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__public_id %}
The public ID of the coworking subscription, represented as a UUID
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__coworking_id %}
Identifier of the coworking where the subscription belongs
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__jira_ticket_key %}
Jira identifier key of the ticket related to the subscription
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__vendor_type %}
Vendor of where this subscription belongs. Wework is the primary vendor 
on the day this table was created, but it's possible to have more vendors in
the future
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__jira_ticket_type %}
They can be Cancel, Invite or null when it's a new ticket
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__status %}
Status of the subscription. It can be new, active or cancelled
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__created_at %}
Timestamp of when a given subscription was created
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__updated_at %}
Timestamp of the last update in a given subscription
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__cancelled_at %}
Timestamp of when a given subscription was cancelled
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__activated_at %}
Timestamp of when a given subscription was activated. Here activated means 
when the status of the subscription = ACTIVE
{% enddocs %}

{% docs stg_deel_public__coworking_accesses__cancellation_scheduled_at %}
Timestamp of when the status of a given subscription will become cancelled
{% enddocs %}

{% docs stg_deel_public__coworking_accesses___fivetran_synced %}
Timestamp of when fivetran synced this record 
{% enddocs %}

