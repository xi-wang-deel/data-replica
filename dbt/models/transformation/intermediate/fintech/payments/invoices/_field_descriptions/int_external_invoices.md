# int_external_invoices

{% docs int_external_invoices__business_id %}
Foreign key linking the invoice to the corresponding business
{% enddocs %}

{% docs int_external_invoices__invoice_id %}
The invoice id
{% enddocs %}

{% docs int_external_invoices__is_paid %}
is paid boolean
{% enddocs %}

{% docs int_external_invoices__issuer_id %}
The id of the issuer
{% enddocs %}

{% docs int_external_invoices__issuer_tax_id %}
The tax id of the issuer
{% enddocs %}

{% docs int_external_invoices__issuer_vat_id %}
The vat id of the issuer
{% enddocs %}

{% docs int_external_invoices__recipient_tax_id %}
The tax id of the recipient
{% enddocs %}

{% docs int_external_invoices__amount_due %}
The amount due of the invoice that won''t change
{% enddocs %}

{% docs int_external_invoices__amount_remaining %}
The amount remaining to pay of the invoice
{% enddocs %}

{% docs int_external_invoices__attachment_filename %}
The name of the file uploaded by the user
{% enddocs %}

{% docs int_external_invoices__currency %}
The currency that the amount fields are in
{% enddocs %}

{% docs int_external_invoices__description %}
The description of the invoice
{% enddocs %}

{% docs int_external_invoices__external_invoice_type %}
We have 2 sources of external invoicing.

Uploaded invoices - ('sorted_public', 'uploaded_invoices')
Generated invoices - ('deel_invoicing', 'invoice')

this will identify which source the invoice comes from
{% enddocs %}

{% docs int_external_invoices__filename %}
The filename of the invoice PDF
{% enddocs %}

{% docs int_external_invoices__footer %}
Free field for the footer of the invoice
{% enddocs %}

{% docs int_external_invoices__has_become_deel_client %}
Boolean; external client that the invoice is sent to becomes a deel client
{% enddocs %}

{% docs int_external_invoices__has_become_sf_lead %}
Boolean; external client that the invoice is sent to is a salesforce lead
{% enddocs %}

{% docs int_external_invoices__has_marketing_interaction_but_not_deel_client %}
Boolean; external client that the invoice is sent to has interacted with deel marketing tools after receiving the invoice (But Not a Deel Client yet)
{% enddocs %}

{% docs int_external_invoices__invoice_number %}
The invoice number
{% enddocs %}

{% docs int_external_invoices__invoice_type %}
The type of invoice
{% enddocs %}

{% docs int_external_invoices__is_non_closed_sf_qualified_lead %}
Boolean; external client that the invoice is sent to is a non-closed salesforce qualified lead
{% enddocs %}

{% docs int_external_invoices__issuer_email %}
The email of the issuer
{% enddocs %}

{% docs int_external_invoices__issuer_name %}
The name of the issuer
{% enddocs %}

{% docs int_external_invoices__issuer_phone %}
The phone number of the issuer
{% enddocs %}

{% docs int_external_invoices__language %}
Language of the invoice
{% enddocs %}

{% docs int_external_invoices__org_company_name %}
Name of the organization where the invoice is sent to
{% enddocs %}

{% docs int_external_invoices__payment_method %}
Free field to describe the payment method of the invoice
{% enddocs %}

{% docs int_external_invoices__recipient_billing_address %}
The billing address of the recipient: street, city, zip code, country
{% enddocs %}

{% docs int_external_invoices__recipient_email %}
Email of the business where the invoice is sent to
{% enddocs %}

{% docs int_external_invoices__recipient_name %}
The name of the recipient
{% enddocs %}

{% docs int_external_invoices__sequencing_index %}
The index of the invoice in the current year
{% enddocs %}

{% docs int_external_invoices__sub_total %}
The sub total without tax of the invoice
{% enddocs %}

{% docs int_external_invoices__tax_amount %}
The total value of the taxes
{% enddocs %}

{% docs int_external_invoices__tax_rate %}
The tax rate of the invoice
{% enddocs %}

{% docs int_external_invoices__total_amount %}
The total value of the invoice including taxes
{% enddocs %}

{% docs int_external_invoices__use_case %}
The use case
{% enddocs %}

{% docs int_external_invoices__created_at %}
Timestamp of when the record was created
{% enddocs %}

{% docs int_external_invoices__due_date %}
The due date of the invoice
{% enddocs %}

{% docs int_external_invoices__issued_at %}
The date the invoice was issued
{% enddocs %}

{% docs int_external_invoices__paid_at %}
The date at which the invoice was paid
{% enddocs %}

{% docs int_external_invoices__updated_at %}
Timestamp of when the record was last updated
{% enddocs %}

{% docs int_external_invoices__voided_at %}
The date the invoice was voided
{% enddocs %}
