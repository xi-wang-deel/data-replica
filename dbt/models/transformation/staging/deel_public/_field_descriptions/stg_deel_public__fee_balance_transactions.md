# stg_deel_public__fee_balance_transactions

{% docs stg_deel_public__fee_balance_transactions__fee_balance_transaction_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__invoice_id %}
Reference to the invoice id that generated this transaction.
It could be the invoice of the prepaid billing contract or the invoice of the fee.
References `public.invoice`
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__organization_id %}
Organization id of the organization that generated this transaction.
References `public.organizations`
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__legal_entity_id %}
Legal Entity that the credits were allocated to.
Use `prepaid_billing_period_allocations` for how billing periods are allocated to legal entity.
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__type %}
type of the transaction.

 * prepaid_billing_funding is the transaction corresponding to accreditation of what client paid for fees upfront plus a benefit agreed with a sales person, 
 * fee_credit is credit granted by deel to incentivize the client to try deel products, 
 * prepaid_billing_expired_credit correspond to a transaction related with remove remaining credit when contract due,
 * fee_debit is the transaction corresponding to the debit of the fee
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__product_type %}
Product Type that the credits were allocated to.
Use `prepaid_billing_period_allocations` for how billing periods are allocated to product type.
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__amount %}
amount of the transaction, can be positive or negative depending on the type of the transaction
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__created_at %}
Timestamp when the fee balance transaction record was created
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__updated_at %}
Timestamp when the fee balance transaction record was last updated
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__canceled_at %}
Timestamp when the fee balance transaction record was canceled
{% enddocs %}