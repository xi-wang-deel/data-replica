
# stg_fivetran_deel__conector_daily_events

{% docs stg_fivetran_deel__conector_daily_events__unique_key %}
A hash unique key built based on the usage_date, connector_id and destination_id fields.
{% enddocs %}

{% docs stg_fivetran_deel__conector_daily_events__usage_date %}
A date field that indicates the monitoring day for the connector events metric.
{% enddocs %}

{% docs stg_fivetran_deel__conector_daily_events__connector_id %}
This field represents Fivetran's connector ID.
{% enddocs %}

{% docs stg_fivetran_deel__conector_daily_events__connector_name %}
This field represents Fivetran's connector name.
{% enddocs %}

{% docs stg_fivetran_deel__conector_daily_events__connector_type %}
This field represents Fivetran's connector type.
{% enddocs %}

{% docs stg_fivetran_deel__conector_daily_events__destination_id %}
This field represents Fivetran's destination id.
{% enddocs %}

{% docs stg_fivetran_deel__conector_daily_events__destination_name %}
This field represents Fivetran's destination name.
{% enddocs %}

{% docs stg_fivetran_deel__conector_daily_events__count_record_modifications %}
The sum of all records modified (includes updates, inserts, and deletes) collected
by Fivetran for the record's usage_date.
{% enddocs %}
