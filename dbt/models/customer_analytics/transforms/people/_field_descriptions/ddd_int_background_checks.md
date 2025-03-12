# ddd_int_background_checks

{% docs ddd_int_background_checks__check_individual_item_id %}
Unique identifier for each background check item and the PK for the table
{% enddocs %}

{% docs ddd_int_background_checks__contract_oid %}
Unique identifier for the background check's contract record
{% enddocs %}

{% docs ddd_int_background_checks__name %}
Name of the background check type or service
{% enddocs %}

{% docs ddd_int_background_checks__status %}
Raw status of the background check from the source system
{% enddocs %}

{% docs ddd_int_background_checks__updated_at %}
Timestamp when the background check record was last updated
{% enddocs %}

{% docs ddd_int_background_checks__background_check_status %}
Standardized background check status mapped from various source statuses to consistent values (PENDING, CANCELED, COMPLETED, REQUESTED)
{% enddocs %}