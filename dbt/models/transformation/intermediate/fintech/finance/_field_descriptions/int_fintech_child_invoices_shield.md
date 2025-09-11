# int_fintech_child_invoices_shield

{% docs int_fintech_child_invoices_shield__adjusted_parent_invoice_id %}
Child invoices with payment_method = 'internal' have 2 parent invoices: the 'normal' parent_invoice and the msa parent invoice (shield_parent_invoice_id)
When aggregating shield invoices, we should almost always use the shield_parent_invoice_id.
The adjusted_shield_parent_invoice_id will use the shield_parent_invoice_id for internal invoices and the parent_invoice_id for the rest. 
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_child_invoice_id %}
invoice_id of shield child invoice linked through shield_msa_invoice_id (fact_invoices) OR shield_source_contract_id (hourly_report)
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_parent_invoice_id %}
parent_invoice_id of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_contract_id %}
Contract_id of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_deposit_refund_id %}
Unique identifier for the shield deposit refund event linked to the contract
{% enddocs %}

{% docs int_fintech_child_invoices_shield__credit_note_invoice_id %}
Identifier for the credit note invoice related to the refund process, from the invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_credit_note_invoice_id %}
Identifier for the credit note invoice related to the refund process, from the shield_child_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices_shield__refund_statement_invoice_id %}
Identifier for the refund statement related to the refund process 
{% enddocs %}

{% docs int_fintech_child_invoices_shield__payment_method %}
Payment method of the invoice
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_payment_method %}
Payment method of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_status %}
Status of the shield invoice (e.g. paid, refunded, processing)
{% enddocs %}

{% docs int_fintech_child_invoices_shield__refund_status %}
Status of the refund invoice for shield deposits
{% enddocs %}

{% docs int_fintech_child_invoices_shield__deposit_refund_source %}
Source that the model uses to define the refund: credit note, off-platform or deposit status
{% enddocs %}

{% docs int_fintech_child_invoices__amount %}
Internal invoice amount
{% enddocs %}

{% docs int_fintech_child_invoices__amount_usd %}
Internal invoice USD amount
{% enddocs %}

{% docs int_fintech_child_invoices__shield_amount %}
Invoice amount of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)
{% enddocs %}

{% docs int_fintech_child_invoices__shield_amount_usd %}
Invoice amount usd of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)
{% enddocs %}

{% docs int_fintech_child_invoices_shield__deel_shield_fee_lc %}
Deel shield fee, Revenue stream id ('5') realized by deel, in LC
{% enddocs %}

{% docs int_fintech_child_invoices_shield__deel_shield_fee_usd %}
Deel shield fee, Revenue stream id ('5') realized by deel, in USD
{% enddocs %}

{% docs int_fintech_child_invoices_shield__credit_note_amount %}
Amount of the credit note invoice related to the refund process, from the invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices_shield__credit_note_amount_usd %}
USD amount of the credit note invoice related to the refund process, from the invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_credit_note_amount %}
Amount of the credit note invoice related to the refund process, from the shield_child_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_credit_note_amount_usd %}
USD amount of the credit note invoice related to the refund process, from the shield_child_invoice_id
{% enddocs %}

{% docs int_fintech_child_invoices_shield__count_shield_child_invoice %}
Count of shield child invoices. 
Link between the invoice and shield_msa_invoice_id OR shield_source_contract_id
{% enddocs %}

{% docs int_fintech_child_invoices_shield__rn_count_shield_child_invoice %}
Row number of the shield_child_invoice_id, used in downstream models to join with duplicates
{% enddocs %}

{% docs int_fintech_child_invoices_shield__total_shield_deposit_lc %}
For shield invoices, amount in LC from hourly_report where type = 'deposit'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__total_shield_deposit_usd %}
For shield invoices, amount in USD from hourly_report where type = 'deposit'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__total_shield_refund_lc %}
For shield invoices, amount in LC from hourly_report where type = 'refund'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__total_shield_refund_usd %}
For shield invoices, amount in USD from hourly_report where type = 'refund'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__total_shield_management_fee_lc %}
For shield invoices, amount in LC from hourly_report where type = 'management_fee'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__total_shield_management_fee_usd %}
For shield invoices, amount in USD from hourly_report where type = 'management_fee'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__total_shield_service_lc %}
For shield invoices, amount in LC from hourly_report where type = 'service_fee'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__total_shield_service_usd %}
For shield invoices, amount in USD from hourly_report where type = 'service_fee'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__extra_shield_source_contract_id %}
For the old shield invoices (with parent_invoice_id), in some cases the shield management_fee from the hourly report is charged in a different invoice.  
This is the contract_id corresponding to the amount being charged extra.
{% enddocs %}

{% docs int_fintech_child_invoices_shield__deel_shield_extra_fee_lc %}
For the old shield invoices (with parent_invoice_id), in some cases the shield management_fee from the hourly report is charged in a different invoice.  
This is the amount in LC corresponding to the amount being charged extra.
{% enddocs %}

{% docs int_fintech_child_invoices_shield__others_hourly_amount_lc %}
Hourly report amount type that's not in 'shield_service', 'deposit', 'refund', 'management_fee'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__others_hourly_amount_usd %}
Hourly report amount type that's not in 'shield_service', 'deposit', 'refund', 'management_fee'
{% enddocs %}

{% docs int_fintech_child_invoices_shield__deel_shield_extra_fee_usd %}
For the old shield invoices (with parent_invoice_id), in some cases the shield management_fee from the hourly report is charged in a different invoice.  
This is the amount in USD corresponding to the amount being charged extra.
{% enddocs %}

{% docs int_fintech_child_invoices_shield__refunded_off_platform %}
Indicates if the refund was processed off-platform
{% enddocs %}

{% docs int_fintech_child_invoices_shield__has_deposit_refund %}
Boolean flag indicating if the invoice is considered refunded
{% enddocs %}

{% docs int_fintech_child_invoices_shield__issued_at %}
Issue date of the child invoice.
{% enddocs %}

{% docs int_fintech_child_invoices_shield__paid_at %}
Paid date of the child invoice.
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_issued_at %}
Issue date of the shield.
{% enddocs %}

{% docs int_fintech_child_invoices_shield__shield_paid_at %}
Paid date of the shield.
{% enddocs %}

{% docs int_fintech_child_invoices_shield__payment_processed_at %}
Timestamp when the shield invoice payment was processed
{% enddocs %}