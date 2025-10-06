# stg_deel_credit_control__cached_overdue_invoices

{% docs stg_deel_credit_control__cached_overdue_invoices__cached_record_id %}
Primary key
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__invoice_id %}
Reference to the Invoice
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__organization_id %}
Reference to the Organization
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__recipient_legal_entity_id %}
Invoice reference to the recipient LegalEntity
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__shield_agreement_datum_id %}
From ShieldAgreementDatumContractConnections of invoice contract
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__currency %}
Currency to use for invoice — contract currency
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__invoice_type %}
Type of invoice
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__contract_type %}
Type of contract
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__product_category %}
Category of product
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__invoice_category %}
Category of invoice
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__amount_lc %}
Invoice amount in invoice currency
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__amount_usd %}
Invoice amount exchanged to USD using current market FX rate
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__days_overdue %}
Days since due date including NetX days
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__net_x_days %}
Days until payment due according to NetX terms for org
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__created_at %}
Timestamp when record was created — by design each 10 minutes
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__updated_at %}
Timestamp when record was updated
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__issued_at %}
Customer facing date of issuing current invoice
{% enddocs %}

{% docs stg_deel_credit_control__cached_overdue_invoices__due_date %}
Timestamp when invoice is due
{% enddocs %}
