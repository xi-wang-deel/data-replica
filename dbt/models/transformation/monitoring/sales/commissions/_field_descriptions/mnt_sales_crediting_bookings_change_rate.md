## mnt_sales_crediting_bookings_change_rate

{% docs mnt_sales_crediting_bookings_change_rate__is_mass_change %}
Boolean flag indicating whether there are signs of a mass change — i.e., if the change rate exceeds the defined threshold.
{% enddocs %}

{% docs mnt_sales_crediting_bookings_change_rate__all_records %}
Total number of active records within the 24 hours preceding the last update.
{% enddocs %}

{% docs mnt_sales_crediting_bookings_change_rate__new_records %}
Number of records first inserted within the 24 hours preceding the last update.
{% enddocs %}

{% docs mnt_sales_crediting_bookings_change_rate__insertion_rate %}
Proportion of new records relative to all active records in the 24-hour window.  
Formula: `new_records / all_records`
{% enddocs %}

{% docs mnt_sales_crediting_bookings_change_rate__deleted_records %}
Number of records that were deleted within the 24 hours preceding the last update.
{% enddocs %}

{% docs mnt_sales_crediting_bookings_change_rate__deletion_rate %}
Proportion of deleted records relative to all active records in the 24-hour window.  
Formula: `deleted_records / all_records`
{% enddocs %}

{% docs mnt_sales_crediting_bookings_change_rate__change_rate %}
Total change rate, calculated as the sum of the insertion and deletion rates.  
Formula: `insertion_rate + deletion_rate`
{% enddocs %}

{% docs mnt_sales_crediting_bookings_change_rate__change_timestamp %}
Timestamp of the most recent update evaluated by the monitoring logic.
{% enddocs %}

{% docs mnt_sales_crediting_bookings_change_rate__threshold %}
Threshold value applied to determine whether the change rate indicates a mass update or deletion.
{% enddocs %}