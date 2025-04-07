## int_treasury_reconciliations

{% docs int_treasury_reconciliations__reconciliation_id %}
PK
{% enddocs %}

{% docs int_treasury_reconciliations__external_financial_account_id %}
Unique identifier for the Financial Account
{% enddocs %}

{% docs int_treasury_reconciliations__receiver_id %}
Unique identifier for the Receiver
{% enddocs %}

{% docs int_treasury_reconciliations__sender_id %}
Unique identifier for the sender.
It's created on analytics, it does not exist in the raw data
{% enddocs %}

{% docs int_treasury_reconciliations__return_id %}
Coalesce between the receiver_id and sender_id
{% enddocs %}

{% docs int_treasury_reconciliations__explanation %}
Describes the transaction
{% enddocs %}

{% docs int_treasury_reconciliations__type %}
Describes the transaction Type:
            1.Failed
            2.Inter-Account
            3.Inter-Company
            4.Returned
            5.Third Party
            6.ThirdParty
            7.Transaction Fee
            8.Undefined
{% enddocs %}

{% docs int_treasury_reconciliations__attachment_counter_party_amount %}
Shows the counter party amount displayed in the document attached
{% enddocs %}

{% docs int_treasury_reconciliations__attachment_counter_party_currency %}
Shows the counter party currency displayed in the document attached
{% enddocs %}

{% docs int_treasury_reconciliations__attachment_amount %}
Shows the amount displayed in the document attached
{% enddocs %}

{% docs int_treasury_reconciliations__attachment_currency %}
Shows the counter party currency displayed in the document attached
{% enddocs %}

{% docs int_treasury_reconciliations__attachment_fx_rate %}
Shows the fx rate displayed in the document attached
{% enddocs %}

{% docs int_treasury_reconciliations__status %}
Shows the data point status 
{% enddocs %}

{% docs int_treasury_reconciliations__difference %}
Amount difference between the attachment and the payment
{% enddocs %}

{% docs int_treasury_reconciliations__is_reconciled %}
Flags if the Reconciliation is True/False
{% enddocs %}

{% docs int_treasury_reconciliations__is_processed %}
Flags if the reconciliation is processed; reconciliations that are not failed/returned
{% enddocs %}

{% docs int_treasury_reconciliations__deel_platform_id %}
Unique identifier to link to an admin event
{% enddocs %}

{% docs int_treasury_reconciliations__deel_platform_type %}
Describes the admin event type
{% enddocs %}

{% docs int_treasury_reconciliations__reconciliation_method %}
Describes the method of the reconciliation:
        1. Attachment: automatic by the system with attachment
        2. Internal: automatic by the system could have attachment or not
        3. Explanation: manual reconciliation
{% enddocs %}

{% docs int_treasury_reconciliations__netsuite_journal_entry_id %}
Unique identifier to link to an Netsuite Migration ID
{% enddocs %}

{% docs int_treasury_reconciliations__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs int_treasury_reconciliations__reconciled_at %}
Timestamp for is_reconciled = true
{% enddocs %}

{% docs int_treasury_reconciliations__reconciled_by %}
If manually reconciled, the email of the person who reconciled the transaction
{% enddocs %}
