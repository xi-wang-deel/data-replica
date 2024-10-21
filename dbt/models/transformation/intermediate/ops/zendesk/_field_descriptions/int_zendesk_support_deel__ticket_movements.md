# int_zendesk_support_deel__ticket_movements

{% docs int_zendesk_support_deel__ticket_movements__unique_key %}
Unique key of model. Formed using original_ticket_id and new_ticket_it
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__linked_ticket_id %}
Unique identifier of the ticket that the conversation has been moved to (escalated, transferred or followed up)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__original_ticket_id %}
Unique identifier of the ticket that the conversation has just moved from
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__root_ticket_id %}
Unique identifier of the ticket that started the movement chain
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_author_id %}
Unique identifier of the user that triggered the ticket movement (eg the person escalating the ticket or creating a followup)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__chain_depth %}
Number of tickets that the new ticket is away from the root.
ie. if ticket A is the root then ticket A to ticket B (chain_depth = 1), ticket B to ticket C (chain depth = 2), ticket A to ticket D (chain depth = 1).
This is not the same as the order of movements
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__is_escalation_declined %}
Relevant for type = escalation. Indicates if the movement from original to new ticket was declined by the new team. Uses 'escalation_declined' tag.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__is_incorrect_escalation %}
Relevant for type = escalation. Indicates if the movement from original to new ticket was an incorrect escalation. Uses various incorrect escalation tags.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_from_level %}
The support level that the conversation has moved from (for escalations this should always be L1); L1, L2, Scale
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_from_group %}
Team that the conversation has moved from
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_to_level %}
The support level that the conversation has moved from (for escalations this should always be L2); L1, L2, Scale
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_to_group %}
Team that the conversation has moved to (for escalations this should always be an L2 or above team)
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_type %}
Type of movement; escalation, deescalation, transfer, followup
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_at %}
Timestamp when the movement was made (created_at timestamp of the new ticket)
{% enddocs %}

