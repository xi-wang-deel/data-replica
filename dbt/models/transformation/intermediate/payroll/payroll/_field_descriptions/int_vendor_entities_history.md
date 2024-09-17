# int_vendor_entities_history

{% docs int_vendor_entities_history__unique_key %}
Table UK. It is the concat of entity ID and vendor
{% enddocs %}

{% docs int_vendor_entities_history__legal_entity_id %}
Entity ID
{% enddocs %}

{% docs int_vendor_entities_history__entity_vendor_order_desc %}
Descending order of vendor created for each entity id
{% enddocs %}

{% docs int_vendor_entities_history__vendor_entity_created_at %}
Timestamp when the entity's vendor was created
{% enddocs %}

{% docs int_vendor_entities_history__lead_vendor_integrated_at %}
Next timestamp of creation of each entity's vendor, in ascending order
{% enddocs %}
