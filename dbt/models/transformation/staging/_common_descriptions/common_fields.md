# Common fields used across the project

{% docs common_fields__fivetran_synced_at %}
The UTC timestamp when Fivetran last successfully synced the row.
{% enddocs %}

{% docs common_fields___fivetran_synced %}
The UTC timestamp when Fivetran last successfully synced the row.
{% enddocs %}

{% docs common_fields__fivetran_synced %}
The UTC timestamp when Fivetran last successfully synced the row.
{% enddocs %}

{% docs common_fields__is_fivetran_deleted %}
The boolean flagging rows that were deleted or the past versions of the rows changed in the source system.
{% enddocs %}

{% docs common_fields__created_at %}
The timestamp when the row was created.
{% enddocs %}

{% docs common_fields__updated_at %}
The timestamp when the row was updated.
{% enddocs %}

{% docs common_fields__deleted_at %}
The timestamp when the row was deleted in the source table.
{% enddocs %}

{% docs common_fields__date_day %}
The day of activity.
{% enddocs %}

{% docs common_fields__activity_month %}
The month of activity.
{% enddocs %}

{% docs common_fields__first_active_month %}
The first month of activity.
{% enddocs %}

{% docs common_fields__last_active_month %}
The last month of activity.
{% enddocs %}

{% docs common_fields__pk %}
The primary key of the table, uniquely identifying each row.
{% enddocs %}

{% docs common_fields__dbt_processed_at %}
Timestamp when the row was processed by dbt.
{% enddocs %}

{% docs common_fields__dbt_scd_id %}
A unique key generated for each snapshotted record.
{% enddocs %}

{% docs common_fields__dbt_updated_at %}
The timestamp of the source record when this snapshot row was inserted.
{% enddocs %}

{% docs common_fields__dbt_valid_from %}
The timestamp when this snapshot row was first inserted.
{% enddocs %}

{% docs common_fields__dbt_valid_to %}
The timestamp when this row became invalidated.
{% enddocs %}

{% docs common_fields__is_current_version %}
Flag for the current (most recent) version of a record.
{% enddocs %}

{% docs common_fields__version_number %}
The version number of a record.
{% enddocs %}

{% docs common_fields__reporting_month %}
The month of reporting.
{% enddocs %}

{% docs common_fields__reporting_date %}
The date of reporting.
{% enddocs %}

{% docs common_fields__unique_key %}
Surrogate key with unique combination of fields 
{% enddocs %}

{% docs common_fields___record_synced_at %}
Timestamp when the record was captured by Estuary.
{% enddocs %}
