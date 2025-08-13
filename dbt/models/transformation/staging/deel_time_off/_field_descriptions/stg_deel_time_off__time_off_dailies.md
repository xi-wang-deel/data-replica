# stg_deel_time_off__time_off_dailies

{% docs stg_deel_time_off__time_off_dailies__id %}
Primary key for the `time_off_dailies` table.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__uid %}
Unique identifier for the time off daily record.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__organization_id %}
FK to Organization. This is part of the data leak prevention: time_off_dailies.time_off_id -> time_offs.id -> time_offs.recipient_profile_id -> profiles.id -> profiles.organization_id
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__time_off_id %}
FK to the time_offs table.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__type %}
Describes the daily type, if it is a working day, holiday, or non-working day.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__description %}
Optional description (e.g., holiday name).
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__amount %}
Amount of time off for the specific day.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies___fivetran_deleted %}
Indicates whether the record was marked as deleted by Fivetran.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__date %}
The specific date for the time off amount.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__created_at %}
Timestamp when the record was created in the source system.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies___fivetran_synced %}
Timestamp when the record was last synced by Fivetran.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__updated_at %}
Timestamp when the record was last updated in the source system.
{% enddocs %}

{% docs stg_deel_time_off__time_off_dailies__deleted_at %}
Timestamp when the record was marked as deleted in the source system.
{% enddocs %}