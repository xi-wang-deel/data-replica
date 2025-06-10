# int_retention_legal_entities_monthly

{% docs int_retention_legal_entities_monthly__unique_key %}
This is a unique key on payroll_legal_entity_id and reporting_month.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__primary_product_code %}
Primary product code assigned to the legal entity for the payroll cycle (e.g., 'usp', 'gp', 'peo').
{% enddocs %}

{% docs int_retention_legal_entities_monthly__first_active_cycle_date_in_month %}
The earliest date in the month on which the payroll legal entity was active in a payroll cycle.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__last_active_cycle_date_in_month %}
The latest date in the month on which the payroll legal entity was active in a payroll cycle.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__previous_cycle_month %}
The previous month where the payroll legal entity had activity, used for retention calculations.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__next_cycle_month %}
The next month where the payroll legal entity had activity, used for retention calculations.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__months_since_last_cycle %}
Number of months elapsed since the previous active payroll cycle month.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__months_to_next_cycle %}
Number of months until the next active payroll cycle month.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__entity_retention_status %}
Categorizes the retention status of the payroll legal entity for the month. Possible values include:
- `new`: First month of activity
- `retained`: Continuously active entity
- `churned`: Entity inactive and not returning soon
- `churn`: Entity has churned (based on inactivity length)
- `return`: Entity has returned after inactivity
{% enddocs %}

{% docs int_retention_legal_entities_monthly__is_retained_start_of_month %}
Boolean flag indicating if the entity was retained or churned at the start of the month.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__is_retained_end_of_month %}
Boolean flag indicating if the entity was retained, new, or returned by the end of the month.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__new_date %}
The date marking the start of the entity's first active cycle (if the status is `new`).
{% enddocs %}

{% docs int_retention_legal_entities_monthly__churn_date %}
The date marking the last active day before the entity churned.
{% enddocs %}

{% docs int_retention_legal_entities_monthly__return_date %}
The date marking the first active day when the entity returned after churn.
{% enddocs %}
