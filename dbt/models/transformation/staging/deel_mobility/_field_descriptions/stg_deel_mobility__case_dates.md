# stg_deel_mobility__case_dates

{% docs stg_deel_mobility__case_dates__id %}
Primary key for the case date record.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__case_id %}
Foreign key of the case associated with the date.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__organization_id %}
The organization ID to which the creation setting belongs inside the public schema. This is a foreign key to the public.organizations table.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__type %}
The type of the case date, indicating its category or purpose.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__details %}
Additional details or metadata associated with the case date.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__name %}
The name or label of the case date.
{% enddocs %}

{% docs stg_deel_mobility__case_dates___fivetran_deleted %}
A boolean flag indicating whether the record has been deleted in the source system.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__deleted_at %}
The timestamp when the record was marked as deleted in the source system.
{% enddocs %}

{% docs stg_deel_mobility__case_dates___fivetran_synced %}
The timestamp when the record was last synced by Fivetran.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__updated_at %}
Update date of the row in the source system.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__created_at %}
Creation date of the row in the source system.
{% enddocs %}

{% docs stg_deel_mobility__case_dates__due_date %}
The due date associated with the case.
{% enddocs %}