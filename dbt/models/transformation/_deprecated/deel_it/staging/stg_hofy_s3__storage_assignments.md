{% docs stg_hofy_s3__storage_assignments__id %}
Primary key for the storage assignment
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__item_id %}
Foreign key UUID for the item being stored
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__management_contract_id %}
Foreign key for the management contract fulfilled by this storage assignment
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__organization_id %}
Foreign key for the customer organization
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__activation_fee_amount %}
Amount of the fee to put the item into storage. We charge a one off fixed activation fee and a monthly storage fee (see storage_monthly_fee_amount)
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__activation_fee_currency %}
Currency for activation_fee_amount
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__activation_fee_gbp %}
Activation fee in GBP
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__at_warehouse_on %}
When the item arrived at the warehouse
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__billing_entity_name %}
Legal name of the customer entity being billed
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__collection_country %}
Country code where the item was collected from
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__collection_with_courier_on %}
For collections, when the courier picked up the item
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__contract_type %}
Whether the item is from a rental, purchase or management contract
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__delivered_on %}
When the item arrived at the storage facility (i.e. warehouse)
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__delivery_country %}
Country code for where the item was stored
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__delivery_with_courier_on %}
For when the item was shipped back out of the warehouse, when the courier picked it up
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__hofy_subsidiary_name %}
Hofy legal entity providing the service
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__management_contract_country %}
Country code of the organization placing the item into storage
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__organization_name %}
Name the organization placing the item into storage
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__ownership %}
Whether the device itself is owned by hofy or the customer organization
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__product_brand %}
Brand of the item being stored
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__product_name %}
Product name of the item being stored
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__status %}
Status os the storage assignment
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__storage_assignment_sequence %}
How many times this item has either stored or re-assigned
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__storage_monthly_fee_amount %}
Monthly fee to store the item for the customer
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__storage_monthly_fee_currency %}
Currency for storage_monthly_fee_amount
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__storage_monthly_fee_gbp %}
Monthly fee to store the item for the customer in GBP
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__warehouse_name %}
Name of the warehouse storing the item
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__collection_cancelled_at %}
When the collection of the item was cancelled, null if not cancelled
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__collection_pending_at %}
When the collection was originally booked, but not when it was to be picked up
{% enddocs %}

{% docs stg_hofy_s3__storage_assignments__delivery_pending_at %}
When the delivery was originall booked, but not when it was due to be picked up
{% enddocs %}


