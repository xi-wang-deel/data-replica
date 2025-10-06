# stg_deel_public__prepaid_billing_period_allocations

{% docs stg_deel_public__prepaid_billing_period_allocations__prepaid_billing_period_allocation_id %}
Unique key.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_period_allocations__prepaid_billing_period_id %}
The Prepaid Billing Period that is getting it's amount allocated to products and legal entities.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_period_allocations__organization_id %}
Organization ID.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_period_allocations__legal_entity_id %}
Legal Entity ID.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_period_allocations__product_type %}
Products for the allocation, e.g. EOR, GP, CONTRACTOR, etc.
These are defined in Salesforce CPQ (Admin_Category__c in opportunity_line_item), as well as a fallback mechanism in the platform backend.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_period_allocations__amount %}
The amount allocated to this product and legal entity. The amount allocated per Billing Period cannot exceed the amount in the Billing Period.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_period_allocations__created_at %}
Timestamp when the allocation was created.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_period_allocations__updated_at %}
Timestamp when the allocation was updated.
{% enddocs %}
