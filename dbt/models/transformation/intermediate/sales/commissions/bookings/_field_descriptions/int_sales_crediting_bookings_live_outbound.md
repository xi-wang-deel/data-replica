# int_sales_crediting_bookings_live_outbound

{% docs int_sales_crediting_bookings_live_outbound__is_deleted_uid %}
true false to say if the record is removed from the live datasets. This is calcualted by looking to see if there is a dbt_valid_to date in the snapshot. If there is this value will be true. 
This is read by MySales and the UID will be removed from the UI
{% enddocs %}
