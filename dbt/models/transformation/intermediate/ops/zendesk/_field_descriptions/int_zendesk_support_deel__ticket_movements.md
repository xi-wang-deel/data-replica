# int_zendesk_support_deel__ticket_movements

## IDs

{% docs int_zendesk_support_deel__ticket_movements__unique_key %}
Unique key of model. Formed using original_ticket_id and new_ticket_it.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__root_ticket_id %}
Unique identifier of the ticket that started the movement chain.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__original_ticket_id %}
Unique identifier of the ticket that the conversation has just moved from.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__original_issue_key %}
Unique ID of the Jira issue that the zendesk ticket came from (normally as a result of an incorrect escalation).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__original_gainsight_cta_id %}
Unique ID of the Gainsight CTA that the Zendesk ticket came from (normally as a result of an incorrect escalation).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__linked_ticket_id %}
Unique identifier of the ticket that the conversation has been moved to (escalated, transferred or followed up).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__linked_issue_key %}
Unique key of the Jira issue that the conversation has been moved to (escalated).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__linked_wb_task_id %}
Unique ID of the WB task that the Zendesk ticket is escalated to.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__linked_gainsight_cta_id %}
Unique ID of the Gainsight CTA that the Zendesk ticket is escalated to.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_author_id %}
Unique identifier of the user that triggered the ticket movement (e.g., the person escalating the ticket or creating a follow-up).
{% enddocs %}

## Strings

{% docs int_zendesk_support_deel__ticket_movements__movement_type %}
Type of movement: escalation, de-escalation, transfer, follow-up.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_from_tool %}
The tool where the movement started, which should always be Zendesk.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_to_tool %}
The tool where the movement ended: Zendesk or Jira.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_from_level %}
The support level that the conversation has moved from (for escalations this should always be L1): L1, L2, Scale.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_to_level %}
The support level that the conversation has moved to (for escalations this should always be L2): L1, L2, Scale.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_from_group %}
Team that the conversation has moved from.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__moved_to_group %}
Team that the conversation has moved to (for escalations this should always be an L2 or above team).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_reason %}
Reason for ticket movement: for escalations this is either rfi or handoff. For de-escalations this is the reason for de-escalation.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_author_name %}
Name of the user who initiated the ticket movement.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_author_role %}
Role of the user who initiated the ticket movement.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__chain_depth %}
Number of tickets that the new ticket is away from the root.
I.e., if ticket A is the root, then ticket A to ticket B (chain_depth = 1), ticket B to ticket C (chain depth = 2), ticket A to ticket D (chain depth = 1). This is not the same as the order of movements.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_order_asc %}
Order of the ticket movements on this root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_order_desc %}
Descending order of the ticket movements on this root ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__duplication_group %}
Description for Duplication Group (VARCHAR).
{% enddocs %}

## Booleans

{% docs int_zendesk_support_deel__ticket_movements__is_escalation_declined %}
Relevant for type = escalation. Indicates if the movement from original to new ticket was declined by the new team. Uses 'escalation_declined' tag.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__is_duplicate %}
Description for Is Duplicate (VARCHAR).
{% enddocs %}

## Timestamps

{% docs int_zendesk_support_deel__ticket_movements__moved_at %}
Timestamp when the movement was made (created_at timestamp of the new ticket).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__movement_ended_at %}
Timestamp when the movement ended, i.e., the support case is no longer active with the "linked" ticket.
This could be because the ticket has been de-escalated, or escalated again.
On Jira issues, this is when the linked issue is resolved, as there is currently no workflow for de-escalating from Jira.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_movements__linked_movement_solved_at %}
The timestamp when the linked ticket/issue/gainsight/WB task is resolved.
{% enddocs %}

## Semi structured data

{% docs int_zendesk_support_deel__ticket_movements__path_nodes %}
Description for Path Nodes (VARCHAR).
{% enddocs %}

