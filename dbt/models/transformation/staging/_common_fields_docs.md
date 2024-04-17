# Common fields used across the project

{% docs common_fields__fivetran_synced_at %}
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
