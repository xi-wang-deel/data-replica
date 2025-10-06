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

{% docs int_hourly_report__ic_mass_csv_upload_id %}
FK to the async task table. If not null, it means that the hourly report was submitted via mass upload flow. Each ic_mass_csv_upload_id is a single csv upload and each csv can have multiple work submissions (hourly reports). Many to 1 relationship.
{% enddocs %}

{% docs int_hourly_report__reporter_type %}
Type of the reporter profile id. (worker, client or other)
{% enddocs %}