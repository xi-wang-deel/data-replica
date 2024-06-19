{% docs deel_public_organization_payment_terms__id %}
Primary Key for the organization payment terms table
{% enddocs %}

{% docs deel_public_organization_payment_terms__updated_at %}
{% enddocs %}

{% docs deel_public_organization_payment_terms__organization_id %}
Reference to the Organization entity.
{% enddocs %}

{% docs deel_public_organization_payment_terms__description %}
Description of the payment terms, example Net 30, Net 15.
{% enddocs %}

{% docs deel_public_organization_payment_terms__created_at %}
{% enddocs %}

{% docs deel_public_organization_payment_terms__days_until_payment_due %}
To indicate total days until a client payment becomes due, example having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel.
{% enddocs %}

{% docs deel_public_organization_payment_terms__type %}
To indicate the type of payment terms set, where N/A means no payment terms set.
{% enddocs %}

{% docs deel_public_organization_payment_terms__status %}
To indicate when a status if the payment term config is current or if it was changed.
{% enddocs %}

{% docs deel_public_organization_payment_terms___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs deel_public_organization_payment_terms___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs deel_public_organization_payment_terms__deleted_at %}
Timestamp when the record was (soft) deleted - null
{% enddocs %}

{% docs deel_public_organization_payment_terms__dbt_scd_id %}
Primary key for the snapshot
{% enddocs %}

{% docs deel_public_organization_payment_terms__dbt_updated_at %}
Timestamp when the snapshot record was last updated via dbt
{% enddocs %}

{% docs deel_public_organization_payment_terms__dbt_valid_from %}
Timestamp when the snapshot record is valid from
{% enddocs %}

{% docs deel_public_organization_payment_terms__dbt_valid_to %}
Timestamp when the snapshot record is valid to. `null` is current time.
{% enddocs %}

{% docs deel_public_organization__eor_early_invoice_currency %}
Currency of EOR early invoices
{% enddocs %}
