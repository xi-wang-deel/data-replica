# int_hourly_report

{% docs int_hourly_report__fx_rate %}
FX rate used to calculate total USD
{% enddocs %}

{% docs int_hourly_report__total_usd %}
Total amount in USD
{% enddocs %}

{% docs int_hourly_report__total %}
Total amount in LC
{% enddocs %}

{% docs int_hourly_report__is_custom_category %}
Whether or not the category is custom - invoice_report_category_id is not null
{% enddocs %}

{% docs int_hourly_report__is_via_mass_upload %}
Whether or not the hourly report was uploaded via the mass upload feature
{% enddocs %}

{% docs int_hourly_report__mass_upload_history_id %}
Id of the mass hourly report upload. FK to mass_upload_history table.
{% enddocs %}
