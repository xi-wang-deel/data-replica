# stg_front_deel__inbox

{% docs stg_front_deel_inbox__inbox_id %}
Inbox Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_inbox__inbox_address %}
Inbox account address
{% enddocs %}

{% docs stg_front_deel_inbox__inbox_type %}
Inbox type depending on the channel (i.e:gmail)
{% enddocs %}

{% docs stg_front_deel_inbox__inbox_name %}
Inbox display name
{% enddocs %}

{% docs stg_front_deel_inbox__inbox_sender_account %}
Inbox sender account
{% enddocs %}

{% docs stg_front_deel_inbox__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}

{% docs stg_front_deel_inbox__fivetran_deleted %}
Fivetran Connector delete timestamp
{% enddocs %}

{% docs stg_front_deel_inbox__is_deeler_personal_inbox %}
Boolean to indicate if the inbox is the personal inbox of a Deel team member. This is identified by matching the inbox sender address with '%.%@deel.com'
{% enddocs %}

{% docs stg_front_deel_inbox__is_legalpad_personal_inbox %}
Boolean to indicate if the inbox is the personal inbox of a Legalpad team member. This is identified by matching the inbox sender address with '%.%@legalpad.io'
{% enddocs %}