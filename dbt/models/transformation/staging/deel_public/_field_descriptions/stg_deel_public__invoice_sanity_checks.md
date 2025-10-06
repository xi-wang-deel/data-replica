# stg_deel_public__invoice_sanity_checks

{% docs stg_deel_public__invoice_sanity_checks__sanity_check_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__subset %}
Invoice sanity check subset
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__found_invoice_count %}
Number of backend invoices found in the check
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__compared_invoice_count %}
Number of backend/invoicing invoices compared in the check
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__mismatch_count %}
Number of data mismatches between Backend DB and Invoicing DB
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__ran_at %}
Date when sanity check was started
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__created_at_from %}
Minimum backend invoice creation timestamp
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__created_at_to %}
Maximum backend invoice creation timestamp
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__mismatch_data %}
List of objects containing mismatches fields between Backend DB and Invoicing DB
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__missing_ids %}
List of backend invoice ids that are not present in Invoicing DB
{% enddocs %}