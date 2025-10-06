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

{% docs int_invoice_attributes__client_balance_transactions_amount %}
The amount of invoice paid using client balance
{% enddocs %}

{% docs int_invoice_attributes__days_since_due_date %}
The amount of invoice paid using client balance
{% enddocs %}

{% docs int_invoice_attributes__days_paid_before_due %}
The amount of invoice paid using client balance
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

{% docs int_invoice_attributes__receivable_status %}
So-called receivable status, based on contract type attached to invoice and initial_receivable_status
{% enddocs %}

{% docs int_invoice_attributes__initial_receivable_status %}
First iteration of a receivable status, used in calculating receivable_status
{% enddocs %}

{% docs int_invoice_attributes__po_number %}
Invoice Purchase Order (PO) number.
When null we use the PR number attached to the contract custom fields.
{% enddocs %}

{% docs int_invoice_attributes__gp_one_off_invoice_reason %}
The reason for when/if the invoice is a GP one-off invoice
{% enddocs %}

{% docs int_invoice_attributes__management_fee_amount %}
Sum of management fee amount for invoice, calculated from invoice line items
{% enddocs %}

{% docs int_invoice_attributes__is_one_off_invoice %}
Whether or not the invoice is a one-off (off-cycle) invoice
{% enddocs %}

{% docs int_invoice_attributes__is_gp_one_off_invoice %}
Whether or not the invoice is a GP one-off invoice
{% enddocs %}

{% docs int_invoice_attributes__is_issued_via_billing_service %}
True if invoice is issued via billing service
{% enddocs %}

{% docs int_invoice_attributes__saas_fee_service_report_period %}
Reporting period for SaaS fee service report associated with the invoice
{% enddocs %}

{% docs int_invoice_attributes__one_off_tool_invoice_service_period_date %}
Service period for invoices created using the one off invoice tool. `null` otherwise.
{% enddocs %}

{% docs int_invoice_attributes__has_payment_adjustment %}
This boolean identifies invoices which have had payment adjustments
{% enddocs %}

{% docs int_invoice_attributes__product_categories %}
Extra product categorization per invoice in order to use for payout status
{% enddocs %}

{% docs int_invoice_attributes__payout_status %}
Payout status of the invoice, based on product category
{% enddocs %}

{% docs int_invoice_attributes__prepaid_billing_credits_amount_usd %}
Sum of prepaid billing credits, in USD. Comes from hourly report, data only available from April 2025 onwards
{% enddocs %}

{% docs int_invoice_attributes__invoice_categories %}
Extra categorization for invoices with custom logic, using the invoice category field, contract id, custom_contract_type and product_category_custom
{% enddocs %}

{% docs int_invoice_attributes__is_paid_on_time %}
Flags if an invoice is paid on time. True if paid on time (on or before due date), false if paid late (after due date)
{% enddocs %}

{% docs int_invoice_attributes__is_ic_auto_approved %}
True if the one of the ic hourly reports that are assoicated with this invoice is auto approved.
{% enddocs %}

{% docs int_invoice_attributes__days_received_before_estimation %}
Number of days between the estimated settlement timestamp and the actual money received for the payment.
{% enddocs %}

{% docs int_invoice_attributes__estimated_settlement_at %}
Estimated timestamp when the payment for this invoice is expected to be received, based on payment provider data.
{% enddocs %}

{% docs int_invoice_attributes__credits_amount_usd %}
Total amount of credits used in the invoice
{% enddocs %}

{% docs int_invoice_attributes__invoice_credit_amount_dif %}
Difference in amount between the credits used in the invoice and the invoice amount
{% enddocs %}

{% docs int_invoice_attributes__is_fully_paid_with_credits %}
Flags if an invoice is fully paid with credits
{% enddocs %}

{% docs int_invoice_attributes__is_partially_paid_with_credits %}
Flags if an invoice is partially paid with credits
{% enddocs %}

{% docs int_invoice_attributes__original_invoice_amount_usd %}
The original, invoice amount in USD. This is the amount of the invoice + the credits used, since if credits are used they are discounted from the final invoice amount.
{% enddocs %}

{% docs int_invoice_attributes__original_invoice_amount_lc %}
The original, invoice amount in LC. This is the amount of the invoice + the credits used, since if credits are used they are discounted from the final invoice amount.
{% enddocs %}

{% docs int_invoice_attributes__payment_method_custom %}
Custom payment method that will flag if alviere is part of the payment method. Uses beneficiary provider, payment method vendor and payment method to build the logic.
{% enddocs %}

{% docs int_invoice_attributes__saas_fees_service_report_period %}
Period the saas fees are attributed to, obtained from service reports
{% enddocs %}

{% docs int_invoice_attributes__days_received_before_estimated %}
Number of days the payment is received before the estimated date. Negative will mean the payment is received after the estimated date.
{% enddocs %}

{% docs int_invoice_attributes__installment_period %}
Number of installment for prepaid billing data to attribute to sales crediting logic. Based on prepaid billing contracts
{% enddocs %}

{% docs int_invoice_attributes__contract_length_years %}
Length of the prepaid billing contract, in years
{% enddocs %}

{% docs int_invoice_attributes__installment_year %}
Year of the installment of the prepaid billing contract
{% enddocs %}
