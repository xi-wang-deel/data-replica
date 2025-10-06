# int_vendor_invoices

{% docs int_vendor_invoices__vendor_bill_id %}
Primary key for the table and unique identifier for 1 vendor bill on Deel
{% enddocs %}

{% docs int_vendor_invoices__vendor_payment_id %}
Unique identifier for the vendor payment linked to the bill when available
{% enddocs %}

{% docs int_vendor_invoices__financial_transaction_id %}
Identifier for the treasury financial transaction associated with the vendor payment
{% enddocs %}

{% docs int_vendor_invoices__deel_legal_entity_id %}
Identifier of the Deel legal entity responsible for the bill or payment
{% enddocs %}

{% docs int_vendor_invoices__financial_account_id %}
Identifier of the treasury financial account used to fund the payment
{% enddocs %}

{% docs int_vendor_invoices__beneficiary_vendor_bank_account_id %}
Identifier of the vendor bank account that receives the payment
{% enddocs %}

{% docs int_vendor_invoices__bill_netsuite_id %}
Identifier of the bill record in the Netsuite accounting system
{% enddocs %}

{% docs int_vendor_invoices__vendor_id %}
Identifier of the vendor in the treasury vendor registry
{% enddocs %}

{% docs int_vendor_invoices__vendor_client_ref %}
Free-form client reference associated with the vendor payment
{% enddocs %}

{% docs int_vendor_invoices__payment_route_type %}
Route classification for the payment indicating domestic or cross_border based on legal entity and vendor bank countries
{% enddocs %}

{% docs int_vendor_invoices__match_case_description %}
Categorization label describing the reconciliation status across bill, payment, Netsuite sync and financial transaction
{% enddocs %}

{% docs int_vendor_invoices__bill_status %}
Current workflow status of the vendor bill
{% enddocs %}

{% docs int_vendor_invoices__vendor_payment_status %}
Current workflow status of the vendor payment
{% enddocs %}

{% docs int_vendor_invoices__legal_entity_country %}
Country of the paying legal entity
{% enddocs %}

{% docs int_vendor_invoices__legal_entity_name %}
Legal name of the paying legal entity
{% enddocs %}

{% docs int_vendor_invoices__financial_account_name %}
Display name of the treasury financial account used for payment
{% enddocs %}

{% docs int_vendor_invoices__payment_type %}
Payment method or rail used for the vendor payment
{% enddocs %}

{% docs int_vendor_invoices__bill_currency %}
Currency of the vendor bill amounts
{% enddocs %}

{% docs int_vendor_invoices__payment_currency %}
Currency used to execute the vendor payment
{% enddocs %}

{% docs int_vendor_invoices__vendor_currency %}
Preferred or registered currency of the vendor
{% enddocs %}

{% docs int_vendor_invoices__bill_reference %}
Reference text used to identify or annotate the bill
{% enddocs %}

{% docs int_vendor_invoices__bill_memo %}
Memo recorded on the bill
{% enddocs %}

{% docs int_vendor_invoices__vendor_memo %}
Memo recorded on the vendor payment
{% enddocs %}

{% docs int_vendor_invoices__vendor_company_name %}
Registered company name of the vendor
{% enddocs %}

{% docs int_vendor_invoices__vendor_status %}
Status of the vendor in TMS
{% enddocs %}

{% docs int_vendor_invoices__vendor_country %}
Country of the vendor’s registration or operations
{% enddocs %}

{% docs int_vendor_invoices__vendor_bank_currency %}
Currency configured for the vendor’s receiving bank account
{% enddocs %}

{% docs int_vendor_invoices__vendor_bank_country %}
Country of the vendor’s receiving bank account
{% enddocs %}

{% docs int_vendor_invoices__bill_amount_total_lc %}
Total bill amount in bill currency
{% enddocs %}

{% docs int_vendor_invoices__bill_amount_total_usd %}
Total bill amount converted to USD
{% enddocs %}

{% docs int_vendor_invoices__credit_amount_total_lc %}
Total vendor credit amount applied to the payment in local currency
{% enddocs %}

{% docs int_vendor_invoices__credit_amount_total_usd %}
Total vendor credit amount applied to the payment in USD
{% enddocs %}

{% docs int_vendor_invoices__credit_amount_unapplied_total_lc %}
Total vendor credits not applied to payments in local currency
{% enddocs %}

{% docs int_vendor_invoices__credit_amount_unapplied_total_usd %}
Total vendor credits not applied to payments in USD
{% enddocs %}

{% docs int_vendor_invoices__amount_total_from_bills_lc %}
Total amount drawn from bills included in the vendor payment in local currency
{% enddocs %}

{% docs int_vendor_invoices__amount_total_from_bills_usd %}
Total amount drawn from bills included in the vendor payment in USD
{% enddocs %}

{% docs int_vendor_invoices__amount_total_from_credits_lc %}
Total amount of the payment covered by applied credits in local currency
{% enddocs %}

{% docs int_vendor_invoices__amount_total_from_credits_usd %}
Total amount of the payment covered by applied credits in USD
{% enddocs %}

{% docs int_vendor_invoices__is_approved_bill %}
Indicates whether the bill is approved or paid
{% enddocs %}

{% docs int_vendor_invoices__has_netsuite_bill %}
Indicates whether the bill has a Netsuite identifier
{% enddocs %}

{% docs int_vendor_invoices__has_financial_transaction %}
Indicates whether a treasury financial transaction exists for the payment
{% enddocs %}

{% docs int_vendor_invoices__is_synced_from_netsuite %}
Indicates whether the bill is synced from Netsuite
{% enddocs %}

{% docs int_vendor_invoices__has_payment_join %}
Indicates whether the bill is linked to a vendor payment
{% enddocs %}

{% docs int_vendor_invoices__is_same_currency_bill_payment %}
Indicates whether bill and payment currencies match
{% enddocs %}

{% docs int_vendor_invoices__is_same_currency_payment_vendor %}
Indicates whether the payment currency matches the vendor currency
{% enddocs %}

{% docs int_vendor_invoices__is_same_country_le_vendor %}
Indicates whether the vendor country matches the legal entity country
{% enddocs %}

{% docs int_vendor_invoices__is_same_country_le_vendor_bank %}
Indicates whether the vendor bank country matches the legal entity country
{% enddocs %}

{% docs int_vendor_invoices__is_vendor_with_bank_details %}
Indicates whether the vendor has bank details on file
{% enddocs %}

{% docs int_vendor_invoices__bill_due_date %}
Due date of the vendor bill
{% enddocs %}

{% docs int_vendor_invoices__bill_posting_period %}
Accounting posting period assigned to the bill
{% enddocs %}

{% docs int_vendor_invoices__bill_issued_at %}
Timestamp when the bill is issued
{% enddocs %}

{% docs int_vendor_invoices__bill_created_at %}
Timestamp when the bill record is created
{% enddocs %}

{% docs int_vendor_invoices__vendor_authorized_at %}
Timestamp when the vendor payment is authorized
{% enddocs %}

{% docs int_vendor_invoices__vendor_created_at %}
Timestamp when the vendor payment record is created
{% enddocs %}

{% docs int_vendor_invoices__vendor_updated_at %}
Timestamp of the last update to the vendor payment record
{% enddocs %}

{% docs int_vendor_invoices__vendor_first_failed_at %}
Timestamp of the first failure event for the vendor payment
{% enddocs %}
