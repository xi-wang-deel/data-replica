# stg_google_sheets_deel__expiry_exceptions

{% docs stg_google_sheets_deel__expiry_exceptions___unique_key %}
Row number in table.
{% enddocs %}

{% docs stg_google_sheets_deel__expiry_exceptions__organization_id %}
Organization ID.
{% enddocs %}

{% docs stg_google_sheets_deel__expiry_exceptions__organization_name %}
Organization Name, for viewing purposes only. Should use `organization_id` instead.
{% enddocs %}

{% docs stg_google_sheets_deel__expiry_exceptions__comments %}
User inputted comment on the exception.
{% enddocs %}

{% docs stg_google_sheets_deel__expiry_exceptions__start_date_raw %}
Raw string of the `start_date`. Can be used to verify if the `try_to_number` of `start_date` failed.
{% enddocs %}

{% docs stg_google_sheets_deel__expiry_exceptions__end_date_raw %}
Raw string of the `end_date`. Can be used to verify if the `try_to_number` of `end_date` failed.
{% enddocs %}

{% docs stg_google_sheets_deel__expiry_exceptions__start_date %}
Start date of the DBC expiry period that the exception is valid for.
I.e. expiry should not occur if the anniversary date or contract end date is within the period of `start_date` to `end_date`.  
{% enddocs %}

{% docs stg_google_sheets_deel__expiry_exceptions__end_date %}
End date of the DBC expiry period that the exception is valid for.
Null if there is no end date to the exception.
I.e. expiry should not occur if the anniversary date or contract end date is within the period of `start_date` to `end_date`.
{% enddocs %}

{% docs stg_google_sheets_deel__expiry_exceptions__inserted_at %}
Timestamp of data ingestion.
{% enddocs %}
