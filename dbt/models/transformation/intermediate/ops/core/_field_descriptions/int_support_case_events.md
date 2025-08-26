# int_support_case_events

{% docs int_support_case_events__duplication_rank %}
The ranking used to determine which ticket movement to pick when there are duplicate movements at the same time.
This happens for multi country tickets - as an escalated ticket is created for each relevant country.
The duplication rank works by taking a descending order by the length of time that the ticket movement is open (ie until the escalated ticket is closed)
This allows us to capture the movement that took the longest (and therefore was the biggest bottle neck)
{% enddocs %}

{% docs int_support_case_events__is_duplication %}
Indicates if this event is the result of a duplicate movement
{% enddocs %}

{% docs int_support_case_events__is_support_case_event %}
Boolean to indicate if this event should be considered for the support case.
These are either events that
- take place in the 'movement active' window (ie only up until there was an escalation or the ticket was solved)
- take place after the final linked ticket has been solved, but the root ticket is not yet solved
- take place before the root was created (chat events)
- is a movement event
{% enddocs %}

{% docs int_support_case_events__linked_solved_at %}
Timestamp when the ticket that this event happened on was solved
{% enddocs %}

{% docs int_support_case_events__max_linked_solved_at %}
Maximum timestamp of when a linked ticket (not the original) was solved across the support case
{% enddocs %}

{% docs int_support_case_events__root_solved_at %}
Timestamp when the root ticket was solved across the support case
{% enddocs %}
