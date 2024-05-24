## dim_treasury_account

{% docs treasury_dim_treasury_account__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs treasury_dim_treasury_account__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs treasury_dim_treasury_account__financial_institution_id %}
Unique identifier for the instition the financial account is linked to
{% enddocs %}

{% docs treasury_dim_treasury_account__treasury_legal_entity_id %}
Unique identifier for the LE the financial account is linked to
{% enddocs %}

{% docs treasury_dim_treasury_account__currency_code %}
Unique identifier for the currecy of the account
{% enddocs %}

{% docs treasury_dim_treasury_account__currency_name %}
Describes the currency name
{% enddocs %}

{% docs treasury_dim_treasury_account__currency_type %}
Currency type, can be fiat or crypto
{% enddocs %}

{% docs treasury_dim_treasury_account__iban %}
Unique identifier for the International Bank Account Number of the account
{% enddocs %}

{% docs treasury_dim_treasury_account__account_use %}
Describes the internal use we give to the account:
    1.Collection
    2.Contractor
    3.EOR
    4.EOR Funding
    5.PSP
    6.Savings
{% enddocs %}

{% docs treasury_dim_treasury_account__account_type %}
Describes the type of account:
            1.Cash assets
            2.Cash liability
            3.Money Market Account
            4.PSP Account
            5.Savings Account
{% enddocs %}

{% docs treasury_dim_treasury_account__swift %}
Unique identifier for the swift transfer code
{% enddocs %}

{% docs treasury_dim_treasury_account__account_number %}
Unique number for the Bank Account
{% enddocs %}

{% docs treasury_dim_treasury_account__is_active %}
Flags if the account is currently active
{% enddocs %}

{% docs treasury_dim_treasury_account__is_subledger_account %}
Subledger accounts are accounts with transactions that are not from deel (e.g. clients)
{% enddocs %}

{% docs treasury_dim_treasury_account__routing_number %}
Unique identifier for the routing number
{% enddocs %}

{% docs treasury_dim_treasury_account__name %}
Account internal name
{% enddocs %}

{% docs treasury_dim_treasury_account__account_deel_group %}
Describes if financial account name is: roots, legalpad, zeitgold, capbase or deel 
{% enddocs %}

{% docs treasury_dim_treasury_account__opening_date %}
Timestamp with the account opening date
{% enddocs %}

{% docs treasury_dim_treasury_account__closing_date %}
Timestamp with the account closing date
{% enddocs %}

## dim_treasury_deel_entity

{% docs treasury_dim_treasury_deel_entity__treasury_legal_entity_id %}
Unique identifier for the LE
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__owner_email %}
Shows the LE owners' email
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__country %}
Shows the LE country
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__zip_code %}
Shows the LE zip code
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__address %}
Shows the LE address
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__city %}
Shows the LE city
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__display_name %}
Shows the LE display name
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__legal_name %}
Shows the LE Legal Name
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__vat_id %}
Shows the LE VAT id
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__tax_code %}
Shows the LE Tax Code
{% enddocs %}

{% docs treasury_dim_treasury_deel_entity__state %}
Shows the LE State
{% enddocs %}

## dim_treasury_external_financial_account

{% docs treasury_dim_treasury_external_financial_account__external_financial_account_id %}
Unique identifier for the Financial Account
{% enddocs %}

{% docs treasury_dim_treasury_external_financial_account__external_legal_entity_id %}
Unique identifier for the LE
{% enddocs %}

{% docs treasury_dim_treasury_external_financial_account__iban %}
Unique identifier for the International Bank Account Number of the account
{% enddocs %}

{% docs treasury_dim_treasury_external_financial_account__name %}
Shows the external account name
{% enddocs %}

{% docs treasury_dim_treasury_external_financial_account__swift %}
Unique identifier for the swift transfer code
{% enddocs %}

{% docs treasury_dim_treasury_external_financial_account__account_number %}
Unique number for the Bank Account
{% enddocs %}

{% docs treasury_dim_treasury_external_financial_account__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs treasury_dim_treasury_external_financial_account__updated_at %}
Timestamp for financial account last update
{% enddocs %}

## dim_treasury_financial_institution

{% docs treasury_dim_treasury_financial_institution__financial_institution_id %}
Unique identifier for the Financial Institution
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__country %}
Shows the Financial Institution Country
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__zip_code %}
Shows the Financial Institution zip code
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__address %}
Shows the Financial Institution address
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__city %}
Shows the Financial Institution city
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__type %}
 Describes the Financial Institution type:
            1.Bank
            2.Payment Service Provider
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__legal_name %}
Shows the Financial Institution Legal Name
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__provider %}
Describes the Financial Institution Provider:
            1.airwallex
            2.brex
            3.coinbase
            4.dlocal
            5.flutterwave
            6.gocardless
            7.idb
            8.jpmThirdParty
            9.jpmorgan
            10.manual
            11.mercury
            12.nium
            13.payoneer
            14.paypal
            15.ramp
            16.rapyd
            17.revolut
            18.stripe
            19.wise
{% enddocs %}

{% docs treasury_dim_treasury_financial_institution__state %}
Shows the Financial Institution state
{% enddocs %}

## fact_client_liabilities

{% docs treasury_fact_client_liabilities__currency %}
Shows the currency for each aggregated liability (PK)
{% enddocs %}

{% docs treasury_fact_client_liabilities__amount %}
Shows the amount for each aggregated liability
{% enddocs %}

## fact_contractor_liabilities

{% docs treasury_fact_contractor_liabilities__currency %}
Shows the currency for each aggregated liability (PK)
{% enddocs %}

{% docs treasury_fact_contractor_liabilities__amount %}
Shows the amount for each aggregated liability
{% enddocs %}

## fact_fx_exposure

{% docs treasury_fact_fx_exposure__currency %}
Shows the currency for each aggregated liability
{% enddocs %}

{% docs treasury_fact_fx_exposure__total_exposure_in_local_currency %}
Shows the exposure for each currency in LC
{% enddocs %}

{% docs treasury_fact_fx_exposure__fx_rate %}
Shows the current  fx exchange rate for that given day and currencies combination
{% enddocs %}

{% docs treasury_fact_fx_exposure__total_exposure_in_usd %}
Shows the exposure for each currency in USD
{% enddocs %}

## fact_fx_orders
{% docs treasury_fact_fx_orders__destination_currency_code %}
Destination currency code
{% enddocs %}

{% docs treasury_fact_fx_orders__source_currency_code %}
Source currency code
{% enddocs %}

{% docs treasury_fact_fx_orders__is_fx_tms_executed %}
Checks if FX order was executed using tms. 
Logic: execute_trade_result is not null and creator_type = 'Admin'
{% enddocs %}

## fact_last_treasury_balance_per_day

{% docs treasury_fact_last_treasury_balance_per_day__date %}
Every calendar day to show the historical balance per day
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__created_at %}
Timestamp for balance creation
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__balance_id %}
Unique identifier of each TMS balance
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__creator_type %}
Describes if the balance was created by system or manually
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__financial_account_key %}
Key identifier of each TMS financial account
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__balance %}
Shows the Account Balance in LC
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__provider %}
Shows the Account Provider
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__name %}
Shows the Account Name
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__currency %}
Shows the Account Currency
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__usd_balance %}
Shows the historical balance in USD for that account
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__fx_rate %}
Shows the fx exchange rate for that given day and currencies combination
{% enddocs %}

{% docs treasury_fact_last_treasury_balance_per_day__balance_monthly_phase %}
Whether the balance is the first or last one for this account this month
{% enddocs %}

## fact_reconciliation_transaction_tags

{% docs treasury_fact_reconciliation_transaction_tags__reconciliation_transaction_tag_id %}
PK
{% enddocs %}

{% docs treasury_fact_reconciliation_transaction_tags__tag_id %}
Shows the tag id
{% enddocs %}

{% docs treasury_fact_reconciliation_transaction_tags__reconciliation_id %}
Shows the reconciliation id
{% enddocs %}

## fact_treasury_balances

{% docs treasury_fact_treasury_balances__balance_id %}
Unique identifier of each TMS balance
{% enddocs %}

{% docs treasury_fact_treasury_balances__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs treasury_fact_treasury_balances__creator_email %}
Shows the Transaction Creator Email
{% enddocs %}

{% docs treasury_fact_treasury_balances__creator_type %}
Describes if the transaction was created by the system or manual
{% enddocs %}

{% docs treasury_fact_treasury_balances__financial_account_key %}
Key identifier of each TMS financial account
{% enddocs %}

{% docs treasury_fact_treasury_balances__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs treasury_fact_treasury_balances__balance %}
Shows the Account Balance in LC
{% enddocs %}

{% docs treasury_fact_treasury_balances__provider %}
Shows the Account Provider
{% enddocs %}

{% docs treasury_fact_treasury_balances__name %}
Shows the Account Name
{% enddocs %}

{% docs treasury_fact_treasury_balances__currency %}
Shows the Account Currency
{% enddocs %}

{% docs treasury_fact_treasury_balances__usd_balance %}
Shows the historical balance in USD for that account
{% enddocs %}

## fact_treasury_reconciliations

{% docs treasury_fact_treasury_reconciliations__reconciliation_id %}
PK
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__external_financial_account_id %}
Unique identifier for the Financial Account
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__receiver_id %}
Unique identifier for the Receiver
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__explanation %}
Describes the transaction
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__type %}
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

{% docs treasury_fact_treasury_reconciliations__attachment_counter_party_amount %}
Shows the counter party amount displayed in the document attached
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__attachment_counter_party_currency %}
Shows the counter party currency displayed in the document attached
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__attachment_amount %}
Shows the amount displayed in the document attached
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__attachment_currency %}
Shows the counter party currency displayed in the document attached
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__attachment_fx_rate %}
Shows the fx rate displayed in the document attached
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__is_reconciled %}
Flags if the Reconciliation is True/False
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__deel_platform_id %}
Unique identifier to link to an admin event
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__deel_platform_type %}
Describes the admin event type
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__reconciliation_method %}
Describes the method of the reconciliation:
        1. Attachment: automatic by the system with attachment
        2. Internal: automatic by the system could have attachment or not
        3. Explanation: manual reconciliation
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__netsuite_journal_entry_id %}
Unique identifier to link to an Netsuite Migration ID
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs treasury_fact_treasury_reconciliations__reconciled_at %}
Timestamp for is_reconciled = true
{% enddocs %}

## fact_treasury_transactions

{% docs treasury_fact_treasury_transactions__financial_transaction_id %}
PK
{% enddocs %}

{% docs treasury_fact_treasury_transactions__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs treasury_fact_treasury_transactions__external_financial_account_id %}
Unique identifier of each TMS external financial account
{% enddocs %}

{% docs treasury_fact_treasury_transactions__reconciliation_id %}
Unique identifier of each TMS Reconciliation
{% enddocs %}

{% docs treasury_fact_treasury_transactions__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs treasury_fact_treasury_transactions__deleted_at %}
Timestamp for financial account deletion
{% enddocs %}

{% docs treasury_fact_treasury_transactions__amount %}
Shows the transaction amount
{% enddocs %}

{% docs treasury_fact_treasury_transactions__currency %}
Shows the transaction currency
{% enddocs %}

{% docs treasury_fact_treasury_transactions__creator_type %}
Describes if the balance was created by system or manually
{% enddocs %}

{% docs treasury_fact_treasury_transactions__creator_email %}
Shows the transaction creator email
{% enddocs %}

{% docs treasury_fact_treasury_transactions__description %}
Gives more details about the transaction
{% enddocs %}

{% docs treasury_fact_treasury_transactions__provider_ref %}
Unique reference to each provider
{% enddocs %}

{% docs treasury_fact_treasury_transactions__provider %}
Shows the provider name
{% enddocs %}

{% docs treasury_fact_treasury_transactions__account_no %}
Shows the account number
{% enddocs %}

{% docs treasury_fact_treasury_transactions__direction %}
Describes the transaction movement (payin or payout):
            1.INCOMING
            2.OUTGOING
{% enddocs %}

{% docs treasury_fact_treasury_transactions__usd_amount %}
Shows the transaction amount in USD
{% enddocs %}

{% docs treasury_fact_treasury_transactions__attachments %}
Describes the attachment name
{% enddocs %}

{% docs treasury_fact_treasury_transactions__explanation %}
Gives more detail on the transaction
{% enddocs %}

{% docs treasury_fact_treasury_transactions__counter_party_currency %}
Shows the counter party currency in the transaction
{% enddocs %}

{% docs treasury_fact_treasury_transactions__counter_party_amount %}
Shows the counter party amount in the transaction
{% enddocs %}

{% docs treasury_fact_treasury_transactions__fee %}
Shows the transaction fee
{% enddocs %}

{% docs treasury_fact_treasury_transactions__provider_fx_rate %}
Exchange rate of the transaction from provider
{% enddocs %}

## treasury_forecast_facts

{% docs treasury_treasury_forecast_facts__forecast_fact_id %}
Unique identifier of each TMS Forecast
{% enddocs %}

{% docs treasury_treasury_forecast_facts__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs treasury_treasury_forecast_facts__forecast_category_id %}
Unique identifier of each TMS Forecast Category
{% enddocs %}

{% docs treasury_treasury_forecast_facts__forecast_type %}
Describes the forecast type:
            1.EOR-Employer-Costs
            2.EOR-Gross-Salary
            3.EOR-Invoices
            4.IC-Invoices
            5.IC-Withdrawal
            6.IC-Withdrawal-Platform
            7.TMS-Account
{% enddocs %}

{% docs treasury_treasury_forecast_facts__amount %}
Shows the forecast amount for an account
{% enddocs %}

{% docs treasury_treasury_forecast_facts__forecast_date %}
Shows the forecast date
{% enddocs %}

{% docs treasury_treasury_forecast_facts__created_at %}
Timestamp for financial account creation
{% enddocs %}

## treasury_forecasts

{% docs treasury_treasury_forecasts__forecast_id %}
Unique identifier of TMS Forecast
{% enddocs %}

{% docs treasury_treasury_forecasts__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs treasury_treasury_forecasts__forecast_category_id %}
Unique identifier of each TMS Forecast Category
{% enddocs %}

{% docs treasury_treasury_forecasts__forecast_type %}
Describes the forecast type:
            1.EOR-Employer-Costs
            2.EOR-Gross-Salary
            3.EOR-Invoices
            4.IC-Invoices
            5.IC-Withdrawal
            6.IC-Withdrawal-Platform
            7.TMS-Account
{% enddocs %}

{% docs treasury_treasury_forecasts__amount %}
Shows the forecast amount for an account
{% enddocs %}

{% docs treasury_treasury_forecasts__forecast_date %}
Shows the forecast date
{% enddocs %}

{% docs treasury_treasury_forecasts__created_at %}
Timestamp for financial account creation
{% enddocs %}

## fact_treasury_unreconciled_transactions

{% docs treasury_fact_treasury_unreconciled_transactions__surrogate_key %}
financial_account_id, reconciliation_id, date_time
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__financial_account_id %}
unique financial account id
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__is_reconciled %}
boolean flag demonstrated
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__tms_loaded_at %}
date transaction was created at
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__date_time %}
Reference date of the table. For this table, it will always be tms_loaded_at + 7
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__treasury_account_name %}
Name of the account
{% enddocs %}

{% docs treasury_fact_treasury_unreconciled_transactions__creator_type %}
String that identifies if the transaction was created by a admin or system
{% enddocs %}

## fact_treasury_missing_balances

{% docs treasury_fact_treasury_missing_balances__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_id %}
Unique treasury balance identifier for each balance record
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_creation_status %}
describes when balance was added relative to the actual date of occurrence
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_creation_status_agg %}
string which captures health of balances added one day after they occur
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__currency %}
denomination of balance
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__usd_balance %}
financial balance in USD
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__has_missing_balance %}
boolean flag which indicates if a financial account balance is missing for a given day
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__has_system_creator_type %}
boolean flag which indicates if a financial account had a creator_type = 'System'
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_at %}
Balance at date. It will autocomplete for missing balances
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__balance_created_at %}
Date the balance was created.
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__first_system_creator_type_at %}
First date the financial_account_id had a creator_type = 'System'
{% enddocs %}

{% docs treasury_fact_treasury_missing_balances__creator_type %}
String that identifies if the transaction was created by a admin or system
{% enddocs %}

## fact_treasury_account_balance_diffs

{% docs treasury_fact_treasury_account_balance_diffs__balance_at %}
date that treasury balances are recorded
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__closing_balance_local_currency %}
closing balance in local currency
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__opening_balance_local_currency %}
opening balance in local currency
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__opening_balance_usd %}
closing balance in USD
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__closing_balance_usd %}
opening balance in USD
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__closing_balance_usd_autofill %}
opening balance in USD, in case of missing balances, it autofill with the previous balance 
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__interest_credit_rate %}
 Annual interest used to calculate credits in notional pool accounts
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__interest_debit_rate %}
 Annual interest used to calculate debits in notional pool accounts
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__notional_pool_interest_usd %}
 Net daily notional pool interest earned 
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__close_open_diff %}
closing_balance_local_currency minus opening_balance_local_currency
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__is_eor_gp_account %}
Checks if financial_account product is EOR or GP
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__is_eor_gp_account_fundable %}
Checks if financial_account product is EOR or GP AND if financial account can be funded by TMS
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__is_eor_gp_account_funded %}
Checks if financial_account product is EOR or GP AND if financial account can be funded by TMS AND was funded by TMS in the month
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__incoming_amount %}
dollar amount of incoming transactions
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__outgoing_amount %}
dollar amount of outgoing transactions
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_incoming_transactions %}
aggregated count of transactions incoming
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_outgoing_transactions %}
aggregated count of transactions outgoing
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_transactions %}
on any given day, a financial_account_id may have many transactions. This is counting how many transactions the account had, and it is agg per direction (incoming or outgoing)
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_incoming_is_reconciled %}
aggregated count of incoming transactions that have been reconciled
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_outgoing_is_reconciled %}
aggregated count of outgoing transactions that have been reconciled
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_is_reconciled %}
aggregated count of both incoming and outgoing transactions that have been reconciled
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__net_transactions_lc %}
total amount transacted and can be incoming or outgoing. Amount in local currency (LC) or USD. This is incoming minus outgoing
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__balance_diff %}
open_close_diff minus the total amount transacted for the record
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__balance_diff_usd %}
Balance diff converted to usd
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__tms_transactions_sum %}
treasury management system transaction sum
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__tms_balance_diff %}
treasury management system balance difference
{% enddocs %}

## intercompany_transactions

{% docs treasury_intercompany_transactions__intercompany_transaction_id %}
surrogate key for intercompany id - this is made up of buyer.buyer_tms_transaction_id', 'reciever.receiver_tms_transaction_id','buyer.created_at
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_tms_transaction_id %}
financial transaction id from buyer side of transactions
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_tms_transaction_id %}
financial transaction id from receiver side of transactions
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_account_no %}
buyer account number
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_account_no %}
receiver account number
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_account_name %}
buyer side account name
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_account %}
buyer account
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_description %}
description of transaction from buyer side
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_account_name %}
receiver side account name
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_account %}
receiver account
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_description %}
description of transaction from receiver side
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_currency %}
currency from buyer side
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_currency %}
currency from receiver side
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_amount %}
buyer amount
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_amount_usd %}
buyer amount in USD
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_counter_party_amount %}

{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_amount %}
receiver amount
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_amount_usd %}
recevier amount in USD
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_fixed_fee %}
buyer side transaction fee
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_provider_rate %}
buyer side provider rate
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_market_fx_rate %}
market FX rate from buyer side
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_fixed_fee %}
receiver side transaction fee
{% enddocs %}

{% docs treasury_intercompany_transactions__fintech_reconciliation %}
(gap between payments INCOMING and OUTGOING in USD) - (total costs) - (accounting FX impact in USD)
{% enddocs %}

{% docs treasury_intercompany_transactions__conversion_fx_impact_lc %}

{% enddocs %}

{% docs treasury_intercompany_transactions__total_costs_lc %}
FX conversion impact + buyer transaction fee in local currency
{% enddocs %}

{% docs treasury_intercompany_transactions__accounting_fx_impact_usd %}
FX conversion impact + buyer transaction fee in USD
{% enddocs %}

{% docs treasury_intercompany_transactions__gap_between_in_and_out_usd %}
difference between buyer amount in USD and receiver amount in USD
{% enddocs %}

{% docs treasury_intercompany_transactions__total_costs %}
FX conversion impact + buyer transaction fee
{% enddocs %}

{% docs treasury_intercompany_transactions__bool_is_currency_buyer_receiver_the_same %}
boolean to indicate whether buyer currency and receiver currency
{% enddocs %}

{% docs treasury_intercompany_transactions__created_at %}
created at date
{% enddocs %}

{% docs treasury_intercompany_transactions__is_wise %}
is_wise boolean to indicate whether transaction belongs to a primary account
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_provider %}
provider name from buyer side of transaction
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_provider %}
provider name from receiver side of transaction
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_legal_entity_id %}
buyer side legal entity id
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_display_name %}
buyer's side display name 
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_name %}
buyer's side legal entity name
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_legal_entity_id %}
receiver side legal entity id
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_display_name %}
receiver side display name 
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_name %}
receiver side legal entity name 
{% enddocs %}

