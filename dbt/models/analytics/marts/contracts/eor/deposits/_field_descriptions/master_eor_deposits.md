
{% docs was_any_deposit_collected %}
Flag (T/F) - was there any deposit paid (either accrual or standard)?
{% enddocs %}

{% docs accrual_deposit_amount_usd %}
Amount in USD of total accrual deposit paid.
{% enddocs %}

{% docs accrual_deposit_amount %}
Amount in local currency of total accrual deposit paid.
{% enddocs %}

{% docs accrual_deposit_amount_money_received %}
Amount in local currency of total accrual deposit paid for which money was received.
{% enddocs %}

{% docs accrual_deposit_amount_usd_money_received %}
Amount in USD of total accrual deposit paid for which money was received.
{% enddocs %}

{% docs count_accrual_deposit_installments_paid %}
How many installments of accrual deposit were paid?
{% enddocs %}

{% docs accrual_deposit_first_invoice_issued_at %}
Timestamp when first accrual deposit invoice was issued.
{% enddocs %}

{% docs accrual_deposit_first_invoice_paid_at %}
Timestamp when first accrual deposit invoice was paid.
{% enddocs %}

{% docs standard_deposit_amount_usd %}
Amount in USD of standard deposit paid.
{% enddocs %}

{% docs standard_deposit_amount %}
Amount in local currency of standard deposit paid.
{% enddocs %}

{% docs standard_deposit_amount_usd_money_received %}
Amount in USD of standard deposit paid for which money was received.
{% enddocs %}

{% docs standard_deposit_amount_money_received %}
Amount in local currency of standard deposit paid for which money was received.
{% enddocs %}

{% docs count_standard_deposit_invoices_paid %}
How many invoices with standard deposits were paid?
{% enddocs %}

{% docs standard_deposit_currency %}
Currency of a paid invoice of EOR_DEPOSIT type.
{% enddocs %}

{% docs standard_deposit_invoice_issued_at %}
Timestamp when standard deposit invoice was issued.
{% enddocs %}

{% docs standard_deposit_invoice_paid_at %}
Timestamp when standard deposit invoice was paid.
{% enddocs %}

{% docs standard_deposit_refund_amount_usd %}
Amount in USD of standard EOR deposit refund paid.
{% enddocs %}

{% docs standard_deposit_refund_amount %}
Amount in local currency of standard EOR deposit refund paid.
{% enddocs %}

{% docs count_standard_deposit_refund_invoices_paid %}
How many invoices with standard EOR deposit refund were paid?
{% enddocs %}

{% docs standard_deposit_refund_currency %}
Currency of a standard EOR deposit refund.
{% enddocs %}

{% docs standard_deposit_refund_invoice_issued_at %}
Timestamp when standard EOR deposit refund invoice was issued.
{% enddocs %}

{% docs standard_deposit_refund_invoice_paid_at %}
Timestamp when standard EOR deposit refund invoice was paid.
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_amount_usd %}
Amount in USD of accrual & severance deposit refund paid.
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_amount %}
Amount in local currency of accrual & severance deposit refund paid.
{% enddocs %}

{% docs count_accrual_and_severance_deposit_refund_invoices_paid %}
How many invoices with accrual & severance deposit refund were paid?
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_currency %}
Currency of an accrual & severance deposit refund.
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_invoice_issued_at %}
Timestamp when accrual & severance deposit refund invoice was issued.
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_invoice_paid_at %}
Timestamp when accrual & severance deposit refund invoice was paid.
{% enddocs %}

{% docs expected_standard_deposit_currency %}
Currency of an invoice of EOR_DEPOSIT type that is currency open, processing or pending.
{% enddocs %}

{% docs expected_standard_deposit_amount_usd %}
Amount in USD of standard deposit expected to be paid - invoice on statuses: open, processing or pending.
{% enddocs %}

{% docs expected_standard_deposit_amount %}
Amount in local currency of standard deposit expected to be paid - invoice on statuses: open, processing or pending.
{% enddocs %}

{% docs expected_standard_deposit_invoice_issued_at %}
Timestamp when standard deposit invoice was issued - invoice on statuses: open, processing or pending.
{% enddocs %}

{% docs shield_deposit_currency %}
Currency of a shield deposit.
{% enddocs %}

{% docs shield_deposit_amount_usd %}
Amount in USD of shield deposit paid.
{% enddocs %}

{% docs shield_deposit_amount %}
Amount in local currency of shield deposit paid.
{% enddocs %}

{% docs count_shield_deposit_invoices_paid %}
How many invoices with shield deposit were paid?
{% enddocs %}

{% docs shield_deposit_first_invoice_issued_at %}
Timestamp when first shield deposit invoice was issued.
{% enddocs %}

{% docs shield_deposit_first_invoice_paid_at %}
Timestamp when first shield deposit invoice was paid.
{% enddocs %}

{% docs shield_deposit_refund_currency %}
Currency of a shield deposit refund.
{% enddocs %}

{% docs shield_deposit_refund_amount_usd %}
Amount in USD of shield deposit refund paid.
{% enddocs %}

{% docs shield_deposit_refund_amount %}
Amount in local currency of shield deposit refund paid.
{% enddocs %}

{% docs shield_deposit_refund_paid_at %}
Date when shield deposit invoice record was set to 'refunded'.
{% enddocs %}

{% docs severance_deposit_amount_usd %}
Amount in USD of severance deposit paid.
{% enddocs %}

{% docs severance_deposit_amount %}
Amount in local currency of severance deposit paid.
{% enddocs %}

{% docs count_severance_deposit_installments_paid %}
How many invoices with severance deposit were paid?
{% enddocs %}

{% docs severance_deposit_first_invoice_issued_at %}
Timestamp when first severance deposit invoice was issued.
{% enddocs %}

{% docs severance_deposit_first_invoice_paid_at %}
Timestamp when first severance deposit invoice was paid.
{% enddocs %}

{% docs standard_deposit_net_position_amount_usd %}
Net position of deposits [USD] - calculated as [standard deposit amount USD] - [standard deposit refund amount USD].
{% enddocs %}

{% docs shield_deposit_net_position_amount_usd %}
Net position of deposits [USD] - calculated as [shield deposit amount USD] - [shield deposit refund amount USD].
{% enddocs %}

{% docs total_deposit_net_position_amount_usd %}
Net position of deposits [USD] - calculated as [accrual deposit amount USD] + [severance deposit amount USD] + [standard deposit amount USD] - [standard deposit refund amount USD] - [accrual and severance deposit refund amount USD] + [shield deposit amount USD] - [shield deposit refund amount USD].
{% enddocs %}
