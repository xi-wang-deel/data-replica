# stg_sorted_public__uploaded_invoices

{% docs stg_sorted_public__uploaded_invoices__business_id %}
Foreign key linking the invoice to the corresponding business
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__uploaded_invoice_id %}
The unique identifier for the row
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__recipient_tax_id %}
The tax id of the recipient
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__attachment_filename %}
The name of the file uploaded by the user
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__currency %}
The currency that the amount fields are in
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__description %}
The description of the invoice
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__invoice_number %}
The invoice number
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__invoice_type %}
The type of invoice
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__recipient_billing_address %}
The billing address of the recipient: street, city, zip code, country
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__recipient_name %}
The name of the recipient
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__tax_amount %}
The total value of the taxes
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__tax_rate %}
The tax rate of the invoice
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__total_amount %}
The total value of the invoice including taxes
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__created_at %}
Timestamp of when the record was created
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__issued_at %}
The date the invoice was issued
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__paid_at %}
The date at which the invoice was paid
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices__updated_at %}
Timestamp of when the record was last updated
{% enddocs %}

{% docs stg_sorted_public__uploaded_invoices___fivetran_synced %}
timestamp of _fivetran syncing record
{% enddocs %}
