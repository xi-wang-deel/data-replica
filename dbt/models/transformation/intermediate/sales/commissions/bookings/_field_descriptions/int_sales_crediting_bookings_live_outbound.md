# int_sales_crediting_bookings_live_outbound

{% docs int_sales_crediting_bookings_live_outbound__is_deleted_uid %}
true false to say if the record is removed from the live datasets. This is calcualted by looking to see if there is a dbt_valid_to date in the snapshot. If there is this value will be true. 
This is read by MySales and the UID will be removed from the UI.
{% enddocs %}

{% docs int_sales_crediting_bookings_live_outbound__updated_at %}
Timestamp indicating when the record was last updated in the source table, derived from the dbt_valid_from and dbt_valid_to fields in dbt’s snapshot.
{% enddocs %}

{% docs int_sales_crediting_bookings_live_outbound__is_included_in_outbound %}
Boolean flag that indicates whether a record should be included in the outbound dataset sent to MySales.
{% enddocs %}
