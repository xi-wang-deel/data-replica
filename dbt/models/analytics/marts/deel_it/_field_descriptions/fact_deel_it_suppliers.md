{% docs fact_deel_it_suppliers__id %}
Primary key for the supplier
{% enddocs %}

{% docs fact_deel_it_suppliers__allowed_currencies %}
List of XXX currency symbols that this supplier works in. Stored as a comma separated string.
{% enddocs %}

{% docs fact_deel_it_suppliers__countries %}
List of countries this supplier delivers to. Stored as a comma separated string.
{% enddocs %}

{% docs fact_deel_it_suppliers__credit_limit_amount %}
Hofys available credit limit with this supplier, in the currency of primary_currency.
{% enddocs %}

{% docs fact_deel_it_suppliers__legal_name %}
Legal entity name of the supplier
{% enddocs %}

{% docs fact_deel_it_suppliers__payment_term %}
Supplier specific payment terms
{% enddocs %}

{% docs fact_deel_it_suppliers__primary_currency %}
Primary currency for fields in this table
{% enddocs %}

{% docs fact_deel_it_suppliers__supplier_billing_country_code %}
Country code for the suppliers billing address
{% enddocs %}

{% docs fact_deel_it_suppliers__supplier_billing_country_name %}
Country name for the suppliers billing address
{% enddocs %}

{% docs fact_deel_it_suppliers__supplier_name %}
Alias or trading name of the supplier
{% enddocs %}

{% docs fact_deel_it_suppliers__supplier_type %}
Whether the supplier is in a core or non core country. Core suppliers generally ship products to our warehouses, non core suppliers generally ship direct to customers.
select distinct supplier_type from marts.dim_suppliers
{% enddocs %}

{% docs fact_deel_it_suppliers__unlimited_credit %}
Whether Hofy has unlimited credit with this supplier
{% enddocs %}

{% docs fact_deel_it_suppliers__created_at %}
When the supplier was entered into our system
{% enddocs %}

