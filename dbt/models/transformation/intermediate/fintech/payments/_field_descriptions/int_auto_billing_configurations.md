# int_auto_billing_configurations

{% docs int_auto_billing_configurations__auto_billing_configuration_id %}
Primary Key
{% enddocs %}

{% docs int_auto_billing_configurations__public_id %}
System public ID
{% enddocs %}

{% docs int_auto_billing_configurations__organization_id %}
Reference to `organizations` table
{% enddocs %}

{% docs int_auto_billing_configurations__payment_method_id %}
Reference to `payment_method` table
{% enddocs %}

{% docs int_auto_billing_configurations__include_group_id %}
ID of the group to filter by
{% enddocs %}

{% docs int_auto_billing_configurations__sender_legal_entity_id %}
Custom sender legal entity, used if bill needs to send the statements from a different legal entity, by default `NULL` sender legal entity will pick the Deel US entity
{% enddocs %}

{% docs int_auto_billing_configurations__recipient_legal_entity_id %}
Custom recipient legal entity, filled only if include_legal_entities field has one value
{% enddocs %}

{% docs int_auto_billing_configurations__notification_type %}
Used to define which way to notify the client or csm with
{% enddocs %}

{% docs int_auto_billing_configurations__local_collection_country %}
Indicates the country related to the local collection meaning a custom sender legal entity is used and the payment statement needs VAT added
{% enddocs %}

{% docs int_auto_billing_configurations__include_group_type %}
Allows to select how to filter the invoices to bill
{% enddocs %}

{% docs int_auto_billing_configurations__emails %}
List of email addresses to send an email if the notification type is `EMAIL`
{% enddocs %}

{% docs int_auto_billing_configurations__include_contract_types %}
Allows to filter invoices by contract type
{% enddocs %}

{% docs int_auto_billing_configurations__include_currencies %}
Currencies of the invoices to be filtered
{% enddocs %}

{% docs int_auto_billing_configurations__billing_schedule_frequency %}
`frequency` from `billing_schedule`
{% enddocs %}

{% docs int_auto_billing_configurations__billing_schedule_type %}
`type` from `billing_schedule`
{% enddocs %}

{% docs int_auto_billing_configurations__billing_schedule_day_of_month %}
`dayOfMonth` from `billing_schedule`
{% enddocs %}

{% docs int_auto_billing_configurations__billing_schedule_day_of_week %}
`dayOfWeek` from `billing_schedule`
{% enddocs %}

{% docs int_auto_billing_configurations__payment_method %}
Payment method type
{% enddocs %}

{% docs int_auto_billing_configurations__payment_method_type %}
Type of payment method, based on the logic included in stg_deel_public__payment_methods
{% enddocs %}

{% docs int_auto_billing_configurations__include_legal_entities %}
List of legal entities to select invoices from
{% enddocs %}

{% docs int_auto_billing_configurations__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs int_auto_billing_configurations__updated_at %}
Timestamp when the record was last updated
{% enddocs %}

{% docs int_auto_billing_configurations__deleted_at %}
Timestamp when the record was soft-deleted
{% enddocs %}

{% docs int_auto_billing_configurations___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs int_auto_billing_configurations___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs int_auto_billing_configurations__billing_schedule %}
Context regarding when to create the statements (e.g. `{type: 'SPECIFIC_DAY', day: 25}` or `{type: 'LAST_DAY_OF_MONTH'}`)
{% enddocs %}
