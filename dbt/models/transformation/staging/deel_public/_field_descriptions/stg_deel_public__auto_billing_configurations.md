# stg_deel_public__auto_billing_configurations

{% docs stg_deel_public__auto_billing_configurations__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__auto_billing_configuration_id %}
Primary key for the auto billing configuration
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__profile_id %}
ProfileId to use to generate the statements
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__organization_id %}
Reference to Organizations table
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__payment_method_id %}
Reference to payment method table
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__sender_legal_entity_id %}
Custom sender legal entity, used if bill needs to send the statements from a different legal entity, by default NULL sender legal entity will pick the Deel US entity
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_group_id %}
Id of the group to filter by
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__attach_payment_statement_to_email_consented_by_profile_id %}
ProfileId of user who consented to attach payment statement to email
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_group_type %}
allows to select how to filter the invoices to bill
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__local_collection_country %}
Indicates the country related to the local collection meaning a custom sender legal entity is used and the payment statement needs VAT added
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__attachment_payment_statement_type %}
Type of payment statement to be attached to email
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__notification_type %}
used to define which way to notify the client or csm with
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations___fivetran_deleted %}
TBD
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__use_client_balance %}
Flag to indicate if the client balance should be used to pay the statement
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__is_pay_group %}
If this configuration is for PayGroup
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__should_initiate_payment %}
Flag to indicate if the payment statement should initiate the payment (status=processing) otherwise the status will be (awaiting_payment)
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__attach_invoice_to_email %}
If invoice should be attached to email
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_fees %}
If the deel fees should be included in the payment statement, however this can be set only in one configuration per organization.
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__attach_payment_statement_to_email_consented_at %}
Datetime when the user consented to attach payment statement to email
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__updated_at %}
Timestamp when the config was updated
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__deleted_at %}
Timestamp when the config was deleted
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__created_at %}
Timestamp when the config was created
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_contract_types %}
allows to filter invoices by contract type
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule %}
context regarding when to create the statements (e.g. {type: "SPECIFIC_DAY", day: 25} or {type: "LAST_DAY_OF_MONTH"})
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule_type %}
Billing schedule specific type
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule_frequency %}
Billing schedule frequency
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule_day_of_month %}
day of month the autobilling configuration is set up
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule_day_of_week %}
day of week the autobilling configuration is set up
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__emails %}
<code><b>SENSITIVE</b></code> List of email addresses to send an email if the notification type is EMAIL
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_currencies %}
currencies of the invoices to be filtered
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_invoice_types %}
allows to filter invoices by invoice type
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_legal_entities %}
List of legal entities to select invoices from
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__custom_payment_instructions %}
Custom payment instructions to use for the statements
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__product_types %}
Product types to include in the auto billing
{% enddocs %}
