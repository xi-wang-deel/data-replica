# stg_deel_it_public__subscription_options

{% docs stg_deel_it_public__subscription_options__subscription_option_id %}
Unique identifier for the subscription option. Primary key for the subscription_options table.
{% enddocs %}

{% docs stg_deel_it_public__subscription_options__subscription_id %}
Foreign key linking to the subscription this option belongs to.
{% enddocs %}

{% docs stg_deel_it_public__subscription_options__billing_entity_id %}
Foreign key linking to the billing entity associated with this subscription option.
{% enddocs %}

{% docs stg_deel_it_public__subscription_options__organization_contract_id %}
Foreign key linking to the organization contract associated with this subscription option.
{% enddocs %}

{% docs stg_deel_it_public__subscription_options__created_by %}
ID of the user who created the subscription option record.
{% enddocs %}

{% docs stg_deel_it_public__subscription_options__updated_by %}
ID of the user who last updated the subscription option record.
{% enddocs %}

{% docs stg_deel_it_public__subscription_options__do_not_renew %}
Boolean flag indicating whether the subscription should not be renewed automatically.
{% enddocs %}

{% docs stg_deel_it_public__subscription_options__created_at %}
Timestamp when the subscription option record was created.
{% enddocs %}

{% docs stg_deel_it_public__subscription_options__updated_at %}
Timestamp when the subscription option record was last updated.
{% enddocs %}
