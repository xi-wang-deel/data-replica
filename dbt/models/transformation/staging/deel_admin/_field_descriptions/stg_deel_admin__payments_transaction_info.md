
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
