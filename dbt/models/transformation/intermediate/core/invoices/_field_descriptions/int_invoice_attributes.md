#int_invoice_attributes

{% docs int_invoice_attributes__invoice_id %}
Primary key
{% enddocs %}

{% docs int_invoice_attributes__contract_id %}
References public.contract.id
{% enddocs %}

{% docs int_invoice_attributes__transformed_contract_oid %}
Transformed contract oid from Deel fees
{% enddocs %}

{% docs int_invoice_attributes__invoice_contract_type %}
Contract type attached to invoice, based on contract "contract type" data
{% enddocs %}

{% docs int_invoice_attributes__internal_invoice_contract_type %}
Contract type attached to invoice, based on "contract type" of internal data
{% enddocs %}

{% docs int_invoice_attributes__final_invoice_contract_type %}
Logic based on criteria for invoice_contract_type and internal_invoice_contract_type
{% enddocs %}

{% docs int_invoice_attributes__primary_product_code %}
Primary product code of the invoice, based on the contract types data generated in this same model
{% enddocs %}

{% docs int_invoice_attributes__first_due_date %}
First date the invoice was due at
{% enddocs %}

{% docs int_invoice_attributes__deleted_at %}
Timestamp when the invoice record was soft-deleted
{% enddocs %}

{% docs int_invoice_attributes___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs int_invoice_attributes___fivetran_synced %}
Timestamp of when the record was synced via Fivetran
{% enddocs %}

{% docs int_invoice_attributes__transformed_contractor_profile_id %}
Contract internal contractor profile id or invoice contractor profile id.
{% enddocs %}

{% docs int_invoice_attributes__transformed_client_profile_id %}
Contract internal client profile id or invoice (client) profile id
{% enddocs %}

{% docs int_invoice_attributes__saas_fees_contract_id %}
The correct contract ID for SaaS fees, as they still set to be -207 and -208 originally.
{% enddocs %}

{% docs int_invoice_attributes__admin_invoice_cycle_type %}
Type of Invoice Cycle as shows up on Contract Details - Payment Cycles modal in admin: one_off, internal_data, cycle
{% enddocs %}

{% docs int_invoice_attributes__payment_method_custom %}
Payment method concatenating the type and vendor of payment methods whenever it's ach, to identify if vendor is alviere or stripe.
{% enddocs %}

{% docs int_invoice_attributes__pro_rata %}
Sum of pro rata type invoice line items
{% enddocs %}

{% docs int_invoice_attributes__pro_rata_percentage %}
Invoice amount divided by the sum of invoice amount plus abs(pro_rata)
{% enddocs %}

{% docs int_invoice_attributes__early_payout_fee %}
Early payout fee from transaction associated with invoice
{% enddocs %}

{% docs int_invoice_attributes__is_eor_invoice %}
Whether or not the invoice is an EOR-related invoice
{% enddocs %}

{% docs int_invoice_attributes__is_management_fee %}
Whether or not the invoice contains a (EOR) management fee line item
{% enddocs %}

{% docs int_invoice_attributes__is_alviere_transaction %}
Flags if the payment statement is paid through a transaction using alviere
{% enddocs %}

{% docs int_invoice_attributes__is_first_time_parent_invoice_per_client %}
Whether or not the (parent) invoice is the first parent invoice for a given client
{% enddocs %}

{% docs int_invoice_attributes__first_child_due_date %}
Min child invoice due date for the parent invoice
{% enddocs %}

{% docs int_invoice_attributes__client_balance_transactions_amount %}
The amount of invoice paid using client balance
{% enddocs %}

{% docs int_invoice_attributes__days_since_due_date %}
The amount of invoice paid using client balance
{% enddocs %}

{% docs int_invoice_attributes__days_paid_before_due %}
The amount of invoice paid using client balance
{% enddocs %}

{% docs int_invoice_attributes__invoice_pdf_document_label %}
The document label id that is displayed on the invoice PDF, in the format "INV-XXXX-XXXXXX"
{% enddocs %}

{% docs int_invoice_attributes__is_net_payment_terms %}
True if it has Net payment terms (has organization payment terms ID on the invoice).
{% enddocs %}

{% docs int_invoice_attributes__is_paid_with_correct_amount %}
Invoice paid with correct amount (actual_amount_paid is null)
{% enddocs %}

{% docs int_invoice_attributes__is_perfectly_paid_parent_invoice %}
Perfectly paid parent invoice = automated (automation_rule_id > 0 or -202), paid on time (money received at < due_date) and with correct amount (actual_amount_paid is null)
{% enddocs %}