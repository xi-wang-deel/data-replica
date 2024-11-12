# int_wiki__page_maintenance_tickets

{% docs int_wiki__page_maintenance_tickets__rank_newest %}
Rank of the ticket within a page by creation date, with 1 being the most recent.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__rank_oldest %}
Rank of the ticket within a page by creation date, with 1 being the oldest.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__cycle_interval_months %}
The maintenance cycle interval in months for each page.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__is_latest_maintenance_ticket %}
Indicates if the ticket is the most recent for the page.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__is_overdue %}
Indicates if the ticket is overdue based on the due date.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__was_overdue %}
Indicates if the ticket was overdue upon resolution.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__is_open %}
Indicates if the ticket is currently open.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__was_resolved %}
Indicates if the ticket was resolved.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__was_rejected %}
Indicates if the ticket was rejected.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__was_closed %}
Indicates if the ticket was closed.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__previous_maintenance_cycle_date %}
The creation date of the previous maintenance ticket for the page.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__next_maintenance_cycle_date %}
The calculated scheduled date for the next maintenance cycle.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__open_at %}
Timestamp when the ticket entered 'Open' status.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__in_progress_at %}
Timestamp when the ticket entered 'In Progress' status.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__reopened_at %}
Timestamp when the ticket was reopened.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__resolved_at %}
Timestamp when the ticket was resolved.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__rejected_at %}
Timestamp when the ticket was rejected.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__closed_at %}
Timestamp when the ticket was closed.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__hours_open_to_resolved_status %}
The number of hours the maintenance ticket remained in 'Open' status before progressing to 'Resolved' status.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__actual_cycle_days %}
The number of days between the previous maintenance ticket creation date and the current maintenance ticket creation date for the page. This indicates the actual cycle time between maintenance events.
{% enddocs %}

{% docs int_wiki__page_maintenance_tickets__days_until_next_cycle %}
The number of days remaining until the next scheduled maintenance cycle, based on the `next_maintenance_cycle_date`.
{% enddocs %}
