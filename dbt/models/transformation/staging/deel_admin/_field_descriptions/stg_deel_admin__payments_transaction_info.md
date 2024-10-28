
# stg_deel_admin__payments_transaction_info

{% docs stg_deel_admin__payments_transaction_info__payments_transaction_id %}
Primary key. References payments.transaction.id
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__payment_type %}
Payment transaction type currently manually defined by fintech: 
client_payment, returned_withdrawal, treasury_transaction, returned_eor, not_specified, or other
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__review_status %}
Review status:
in_progress, skipped, pending, or completed
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__allocation_status %}
Explains for each payment_transaction_id if the payment allocation was:
ALLOCATION_STATUS, FULLY_ALLOCATED, UNALLOCATED, or PARTIALLY_ALLOCATED
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__withdrawal_id %}
Linked withdrawal id (used for returned_withdrawal payment type)
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__organization_id %}
Organization id reference for the transaction
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__org_id_source %}
Indicates the source of the organization ID, AI or a Transactional source
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__allocated_amount %}
Represents the current allocated amount
{% enddocs %}

