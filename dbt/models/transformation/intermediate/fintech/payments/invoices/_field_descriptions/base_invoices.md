# base_invoices

{% docs base_invoices__team_id %}
References public.teams.id.
When the invoice's team id is null, uses the team id from the root invoice.
{% enddocs %}

{% docs base_invoices__contract_team_id %}
References public.teams.id.
The team id attached to the contract that is attached to the invoice
{% enddocs %}

{% docs base_invoices__organization_id %}
References public.organization.id.
When invoice's org is null, uses the root invoice org or the invoice team org or the root invoice team org.
{% enddocs %}

{% docs base_invoices__sender_legal_entity_id %}
Legal entity id of invoice sender, public.legalentities.id.
When the invoice's sender legal entity id is null, uses the legal entity id of the EOR contract attached to the invoice.
{% enddocs %}

{% docs base_invoices__transformed_contract_oid %}
Transformed contract oid from Deel fees
{% enddocs %}

{% docs base_invoices__outstanding_balance_payment_id %}
Outstanding balance payment id from Deel fees
{% enddocs %}

{% docs base_invoices__transformed_contractor_profile_id %}
Contract internal contractor profile id or invoice contractor profile id.
{% enddocs %}

{% docs base_invoices__transformed_client_profile_id %}
Contract internal client profile id or invoice (client) profile id
{% enddocs %}

{% docs base_invoices__saas_fees_contract_id %}
The correct contract ID for SaaS fees, as they still set to be -207 and -208 originally.
{% enddocs %}

{% docs base_invoices__admin_dash_link %}
Admin dashboard url link to invoice
{% enddocs %}

{% docs base_invoices__gp_one_off_invoice_reason %}
The reason for when/if the invoice is a GP one-off invoice
{% enddocs %}

{% docs base_invoices__po_number %}
Invoice Purchase Order (PO) number.
When null we use the PR number attached to the contract custom fields.
{% enddocs %}

{% docs base_invoices__admin_invoice_cycle_type %}
Type of Invoice Cycle as shows up on Contract Details - Payment Cycles modal in admin: one_off, internal_data, cycle
{% enddocs %}

{% docs base_invoices__refunded_invoice_admin_dash_link %}
Admin dashboard url link to the invoice that this invoice is a credit note/refund for
{% enddocs %}

{% docs base_invoices__refunded_invoice_type %}
Type for the invoice that this invoice is a credit note/refund for
{% enddocs %}

{% docs base_invoices__invoice_pdf_document_label %}
The document label id that is displayed on the invoice PDF, in the format "INV-XXXX-XXXXXX"
{% enddocs %}

{% docs base_invoices__invoice_contract_type %}
Contract type attached to invoice, based on contract "contract type" data
{% enddocs %}

{% docs base_invoices__internal_invoice_contract_type %}
Contract type attached to invoice, based on "contract type" of internal data
{% enddocs %}

{% docs base_invoices__final_invoice_contract_type %}
Logic based on criteria for invoice_contract_type and internal_invoice_contract_type
{% enddocs %}

{% docs base_invoices__business_unit %}
Logic based on invoice type and final_invoice_contract_type to derive product business unit
{% enddocs %}

{% docs base_invoices__netx_description %}
Most recent active organization payment terms description, example Net 30, Net 15.
{% enddocs %}

{% docs base_invoices__netx_type %}
Most recent active organization payment terms type
{% enddocs %}

{% docs base_invoices__initial_receivable_status %}
First iteration of a receivable status, used in calculating receivable_status
{% enddocs %}

{% docs base_invoices__receivable_status %}
So-called receivable status, based on contract type attached to invoice and initial_receivable_status

Real invoice status (pending / processing / overdue) that matches what client sees in the platform
{% enddocs %}

{% docs base_invoices__saas_fees_contract_type %}
Contract type associated with SaaS fees, attached to the invoice
{% enddocs %}

{% docs base_invoices__fx_rate %}
FX rate used for invoice amount
{% enddocs %}

{% docs base_invoices__fx_rate_payment %}
FX rate used for invoice payment amount
{% enddocs %}

{% docs base_invoices__amount_usd %}
Invoice amount in USD
{% enddocs %}

{% docs base_invoices__payment_amount_usd %}
Invoice payment amount in USD
{% enddocs %}

{% docs base_invoices__severance_accrual_amount %}
Sum of severance accrual amount for invoice, calculated from invoice line items
{% enddocs %}

{% docs base_invoices__management_fee_amount %}
Sum of management fee amount for invoice, calculated from invoice line items
{% enddocs %}

{% docs base_invoices__pro_rata %}
Sum of pro rata type invoice line items
{% enddocs %}

{% docs base_invoices__pro_rata_percentage %}
Invoice amount divided by the sum of invoice amount plus abs(pro_rata)
{% enddocs %}

{% docs base_invoices__total_saas_fee_local_currency %}
Total SaaS fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_custom_domain_fee_local_currency %}
Total custom domain fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_equipment_fee_local_currency %}
Total equipment fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_dpa_fee_local_currency %}
Total DPA fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_outstanding_balance_local_currency %}
Total outstanding balance in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_deel_premium_fee_local_currency %}
Total Deel premium fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_contractor_services_local_currency %}
Total contractor services in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_deel_fees_local_currency %}
Total Deel fees in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_saas_fee_usd %}
Total SaaS fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_custom_domain_fee_usd %}
Total custom domain fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_equipment_fee_usd %}
Total equipment fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_dpa_fee_usd %}
Total DPA fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_outstanding_balance_usd %}
Total outstanding balance in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_deel_premium_fee_usd %}
Total Deel premium fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_deel_fees_usd %}
Total Deel fees in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_contractor_services_usd %}
Total contractor services in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__netx_days_until_payment_due %}
Days until next payment according to the most recent active organization payment terms

To indicate total days until a client payment becomes due.
Example: having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel.
{% enddocs %}

{% docs base_invoices__early_payout_fee %}
Early payout fee from transaction associated with invoice
{% enddocs %}

{% docs base_invoices__early_payout_fee_usd %}
early_payout_fee in USD
{% enddocs %}

{% docs base_invoices__fx_exchange_fee_local_currency %}
FX exchange fee associated with the invoice in payment currency
{% enddocs %}

{% docs base_invoices__fx_exchange_fee_usd %}
FX exchange fee associated with the invoice in USD
{% enddocs %}

{% docs base_invoices__is_one_off_invoice %}
Whether or not the invoice is a one-off (off-cycle) invoice
{% enddocs %}

{% docs base_invoices__is_gp_one_off_invoice %}
Whether or not the invoice is a GP one-off invoice
{% enddocs %}

{% docs base_invoices__is_severance_accrual %}
Whether or not the invoice contains a (EOR) severance accrual line item
{% enddocs %}

{% docs base_invoices__is_management_fee %}
Whether or not the invoice contains a (EOR) management fee line item
{% enddocs %}

{% docs base_invoices__is_full_refund %}
Whether or not the (credit note) invoice amount is equal to the amount on the invoice being refunded
{% enddocs %}

{% docs base_invoices__is_first_time_parent_invoice_per_client %}
Whether or not the (parent) invoice is the first parent invoice for a given client
{% enddocs %}

{% docs base_invoices__was_ever_first_time_parent_invoice_per_client %}
Whether or not the (parent) invoice was ever the first time parent invoice for a given client
{% enddocs %}

{% docs base_invoices__is_eor_invoice %}
Whether or not the invoice is an EOR-related invoice
{% enddocs %}

{% docs base_invoices__is_overdue %}
Whether or not the invoice is overdue
{% enddocs %}

{% docs base_invoices__does_credit_note_amount_match_severance_accrual %}
Whether or not the amount on the credit note matches the sum of severance accrual line items.
This indicates that the credit note invoice is only for severance accrual.
{% enddocs %}

{% docs base_invoices__does_credit_note_amount_match_mgmt_fee %}
Whether or not the amount on the credit note matches the sum of management fee line items.
This indicates that the credit note invoice is only for management fees.
{% enddocs %}

{% docs base_invoices__saas_fee_service_report_period %}
Reporting period for SaaS fee service report associated with the invoice
{% enddocs %}

{% docs base_invoices__one_off_tool_invoice_service_period_date %}
Service period for invoices created using the one off invoice tool. `null` otherwise.
{% enddocs %}

{% docs base_invoices__deleted_at %}
If the invoice record has been hard deleted then this is when the record was synced to the data warehouse via Fivetran.
Otherwise, it is the timestamp when the record was (soft) deleted.
{% enddocs %}

{% docs base_invoices__netx_due_date %}
Due date accounting for the NetX terms
{% enddocs %}

{% docs base_invoices__first_due_date %}
First due date of the invoice
{% enddocs %}

{% docs base_invoices__last_due_date %}
Most recent due date of the invoice
{% enddocs %}

{% docs base_invoices__first_processing_at_status %}
Timestamp when the invoice first was in processing status
{% enddocs %}

{% docs base_invoices__first_frontend_pending_at %}
Timestamp when the invoice first was in pending status, according to frontend platform behaviour (attempting to mimic frontend behaviour)
{% enddocs %}

{% docs base_invoices__first_child_due_date %}
Min child invoice due date for the parent invoice
{% enddocs %}

{% docs base_invoices__client_balance_transactions_amount %}
The amount of invoice paid using client balance
{% enddocs %}

{% docs base_invoices__invoice_transactions_amount %}
The sum of pay-in transaction associated with the invoice
{% enddocs %}

{% docs base_invoices__fee_credit_applied %}
The amount of invoice paid using Deel billing credits
{% enddocs %}

{% docs base_invoices__child_due_date %}
Modified child invoice due date which takes into account NetX payment terms
{% enddocs %}

{% docs base_invoices__is_contract_shielded %}
True if contract is shielded
{% enddocs %}

{% docs base_invoices__is_issued_via_billing_service %}
True if invoice is issued via billing service
{% enddocs %}
