# stg_seeds__crediting_value_rev_streams

{% docs stg_seeds__crediting_value_rev_streams__crediting_value_rule %}
Category defined by the Sales Data Team that determines which crediting logic applies to a given revenue stream.
{% enddocs %}

{% docs stg_seeds__crediting_value_rev_streams__revenue_stream_id %}
Identifier of the Revenue Stream ID used across reporting and ARR flows.
{% enddocs %}

{% docs stg_seeds__crediting_value_rev_streams__comparison_revenue_stream_id %}
This field is used when there is changes in the Revenue Stream ID (e.g., GP). By default, it equals the revenue_stream_id
Helper field for re-mappings of revenue streams (e.g., renumbering in GP). By default, it equals `revenue_stream_id`.
{% enddocs %}

{% docs stg_seeds__crediting_value_rev_streams__contract_category %}
Indicates whether this revenue stream is attached to a specific contract or is organization-level (Default: `organization`).
{% enddocs %} 

{% docs stg_seeds__crediting_value_rev_streams__is_payment_credit_date %}
Boolean flag that controls which timestamp is used as the crediting date:
- `true` (general rule): use the payment date.
- `false` (exception): use the revenue recognition date (e.g., PEO-like scenarios).
{% enddocs %} 