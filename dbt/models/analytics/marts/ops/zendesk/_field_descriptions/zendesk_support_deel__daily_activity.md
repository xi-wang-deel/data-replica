# zendesk_support_deel__daily_activity

## Primary key
{% docs zendesk_support_deel__daily_activity__key %}
Unique key of the model
{% enddocs %}

## IDs

## Strings

## Booleans
{% docs zendesk_support_deel__daily_activity__has_tpt_sla_breach %}
Flag to indicate if the ticket has breached the TPT SLA on or before this date
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_created %}
Flag to indicate if the ticket was created on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_reopened_today %}
Flag to indicate that the ticket has moved to an open state since the previous day.
(ie. the day before it was closed, today it is open)
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_backlog %}
Flag to indicate if the ticket is in a open, hold, pending or new state at the end of the day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_closed %}
Flag to indicate if the ticket is in a solved, closed or deleted state at the end of the day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_solved_today %}
Flag to indicate that the ticket has moved to a solved state since the previous day.
(ie. the day before it was open, today it is solved)
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_frt_breached %}
Flag to indicate that the ticket had an FRT breach on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_nrt_breached %}
Flag to indicate that the ticket had an NRT breach on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_tpt_breached %}
Flag to indicate that the ticket had a TPT breach on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_trt_breached %}
Flag to indicate that the ticket had a TRT breach on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__has_been_transferred_from_another_group %}
Flag to indicate if the ticket has been transferred from another group since the previous day. 
Looks at the EOD group from the previous day compared to the EOD group on this day.
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__has_been_transferred_from_another_group_category %}
Flag to indicate if the ticket has been transferred from another group category since the previous day.
Looks at the EOD group category from the previous day compared to the EOD group category on this day.
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_transferred_to_another_group_tomorrow %}
Flag to indicate that the ticket is being transferred to another group the next day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__is_transferred_to_another_group_category_tomorrow %}
Flag to indicate that the ticket is being transferred to another group category the next day
{% enddocs %}

## Numerics
{% docs zendesk_support_deel__daily_activity__d_day_number %}
Number of days since some reference point
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__days_since_created %}
Number of days since the ticket was created
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__days_since_first_escalated %}
Number of days since the ticket was first escalated
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__business_days_since_frt_first_breached_and_still_unreplied %}
Number of business days since the first FRT breach that is still unreplied
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__business_days_since_nrt_first_breached_and_still_unreplied %}
Number of business days since the first NRT breach that is still unreplied
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__business_days_since_tpt_first_breached_and_still_unsolved %}
Number of business days since the first TPT breach that is still unsolved
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__total_assignee_changes_to_date %}
Rolling count of the number of assignee changes this ticket has seen up to and including this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__total_handlings_to_date %}
Rolling count of the number of handlings (defined in events history) this ticket has had up to and including this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__total_distinct_assignees_to_date %}
Rolling count of the number of distinct assignees that the ticket has had up to and including this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__times_reopened_today %}
Number of times that the ticket was reopened on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__assignee_changes %}
Number of assignee changes this ticket has seen on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__handlings %}
Number of handlings (defined in events history) this ticket has had on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__distinct_assignees_on_ticket_this_day %}
Number of distinct assignees that the ticket has had on this day
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__escalations_to_zd %}
Number of escalations to Zendesk
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__escalations_to_jira %}
Number of escalations to Jira
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__incorrect_escalations_to_zd %}
Number of incorrect escalations to Zendesk
{% enddocs %}

{% docs zendesk_support_deel__daily_activity__incorrect_escalations_to_jira %}
Number of incorrect escalations to Jira
{% enddocs %}


