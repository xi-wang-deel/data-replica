# int_zendesk_support_deel__ticket_comments_aggregated

## IDs

---

## Strings

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_ticket_comment %}
First comment made on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_comment_public_or_internal %}
First comment made was public or internal note
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_comment_from_agent_or_requester %}
Last comment made on the ticket was done by the agent or requester
{% enddocs %}

---

## Numerics

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_public_comments %}
The total number of public comments in the ticket, including those made by agents, requesters, and submitters. This metric accounts for all publicly visible interactions within a ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_agent_public_comments %}
The total number of public comments left on the ticket by an agent. This metric includes only the publicly visible comments made by agents handling the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_requester_public_comments %}
The total number of public comments left on the ticket by the requester. This metric counts only the publicly visible comments made by the individual who is indicated as requester of the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_hrx_public_comments %}
The total number of public comments left on the ticket by the HRX team. This metric counts a comment as an HRX public comment only when the comment body contains specific keywords such as 'employee' or 'experience' and is publicly visible.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_internal_comments %}
The total number of internal comments left on the ticket by agents or requesters.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_agent_internal_comments %}
The total number of internal comments left on the ticket by an agent.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_requester_internal_comments %}
The total number of internal comments left on the ticket by the requester.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_attachments %}
The total number of attachments left on the ticket by agents or requesters.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_agent_attachments %}
The total number of attachments left on the ticket by an agent.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__number_of_requester_attachments %}
The total number of attachments left on the ticket by the requester.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__length_first_ticket_comment %}
Length in characters of the comment made on the ticket
{% enddocs %}

---

## Timestamps

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_public_comment_created_at %}
Timestamp of when the first public comment was created.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_internal_comment_created_at %}
Timestamp of when the first internal comment was created.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_agent_public_comment_created_at %}
Timestamp of when the first public comment was created by an agent.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_requester_public_comment_created_at %}
Timestamp of when the first public comment was created by the requester.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_public_comment_created_at %}
Timestamp for Last Public Comment in the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_agent_public_comment_created_at %}
Timestamp for Agent Last Public Comment
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_requester_public_comment_created_at %}
Timestamp for Requester Last Public Comment
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_cx_public_comment_created_at %}
Timestamp of the last public comment created by a customer support agent on the ticket. A customer support agent is defined as one belonging to a group mapped under either 'Support L1' or 'Support L2' group categories in Zendesk.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_hrx_public_comment_created_at %}
Timestamp of the last public comment created by an HRX agent on the ticket. A HRX agent is defined as one belonging to a group mapped under either 'HR Experience' group categories in Zendesk.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_payroll_public_comment_created_at %}
Timestamp of the last public comment created by a Payroll agent on the ticket. A Payroll agent is defined as one belonging to a group mapped under either 'Payroll' group categories in Zendesk.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_comment_created_at %}
Timestamp of when the first comment was created.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_agent_comment_created_at %}
Timestamp of when the first comment was created by an agent (both internal or public).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__first_requester_comment_created_at %}
Timestamp of when the first comment was created by the requester (both internal or public).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_comment_created_at %}
Timestamp of when the last comment was created (both internal or public).
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_agent_comment_created_at %}
Timestamp for the last comment made by an agent on the ticket, whether internal or public. This metric captures the creation time of the most recent agent comment in the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__last_requester_comment_created_at %}
Timestamp for the last comment made by the requester on the ticket, whether internal or public. This metric captures the creation time of the most recent comment from the ticket requester.
{% enddocs %}

---

## Semi-structured data

{% docs int_zendesk_support_deel__ticket_comments_aggregated__agent_comments_list %}
List of all comments left on the ticket by an agent. This is primarily used for filtering in Looker.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__agent_public_comments_list %}
List of all public comments left on the ticket by agents. This is primarily used for filtering in Looker.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__agent_internal_comments_list %}
List of all internal comments left on the ticket by agents. This is primarily used for filtering in Looker.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__requester_comments_list %}
List of all public comments left on the ticket by an end user. This is primarily used for filtering in Looker.
{% enddocs %}

{% docs int_zendesk_support_deel__ticket_comments_aggregated__all_comments_list %}
List of all public comments left on the ticket by any user. This is primarily used for filtering in Looker.
{% enddocs %}

