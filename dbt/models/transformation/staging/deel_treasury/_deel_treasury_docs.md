# stg_deel_treasury__financial_account_balances_transaction_diffs

{% docs deel_treasury__financial_account_balances_transaction_diffs__id %}
Financial account transaction balance difference unique identifier 
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__financial_account_id %}
Financial account unique id
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__transactions_sum %}
Transaction sum
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__balance_diff %}
Transaction difference
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__calculation_day %}
Date that record was calculated
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__created_at %}
Date record was created
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__fivetran_deleted %}
Fivetran deleted timestamp
{% enddocs %}

{% docs deel_treasury__financial_account_balances_transaction_diffs__fivetran_synced %}
Fivetran synced timestamp
{% enddocs %}

# stg_deel_treasury_date_balances

{% docs deel_treasury__deel_treasury_date_balances__balance_id %}
Id
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__creator_user_id %}
Added by type
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__creator_type %}
Added by type
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__financial_account_key %}
Surrogate key made up of provider, name and currency, else financial account id
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__provider %}
Provider name
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__name %}
Account name
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__currency %}
Denomination of balance
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__balance %}
Balance of financial account on given date in denominated currency
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__balance_usd %}
Balance of financial account on given date in USD
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__created_at %}
Timestamp at which recorded was created
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__deleted_at %}
Casting of null as a timestamp 
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances__balance_date %}
Date in which balance record occurred. Not to be confused for when record was created as a data point
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances___fivetran_deleted %}
Boolean value for value deleted from fivetran deleting record
{% enddocs %}

{% docs deel_treasury__deel_treasury_date_balances___fivetran_synced %}
Timestamp for fivetran syncing data
{% enddocs %}

# stg_deel_treasury__transaction

{% docs deel_treasury__treasury_transaction__transaction_id %}
Id
{% enddocs %}

{% docs deel_treasury__treasury_transaction__contract_id %}
Contract id
{% enddocs %}

{% docs deel_treasury__treasury_transaction__advance_id %}

{% enddocs %}

{% docs deel_treasury__treasury_transaction__item_id %}
Optional id of any entity related to transaction Invoice->id|Profile->id|uuid
{% enddocs %}

{% docs deel_treasury__treasury_transaction__deel_card_tx_id %}

{% enddocs %}

{% docs deel_treasury__treasury_transaction__repayment_id %}

{% enddocs %}

{% docs deel_treasury__treasury_transaction__transaction_type %}
Pay in or pay out type of transaction
{% enddocs %}

{% docs deel_treasury__treasury_transaction__amount %}
Amount in USD
{% enddocs %}

{% docs deel_treasury__treasury_transaction__currency %}
Currency of transaction
{% enddocs %}

{% docs deel_treasury__treasury_transaction__pending %}

{% enddocs %}

{% docs deel_treasury__treasury_transaction__completed_at %}
Datetime when transaction is completed
{% enddocs %}

{% docs deel_treasury__treasury_transaction__created_at %}

{% enddocs %}

{% docs deel_treasury__treasury_transaction__updated_at %}
Updated at timestamp
{% enddocs %}

{% docs deel_treasury__treasury_transaction__deleted_at %}
Timestamp deleted at
{% enddocs %}

{% docs deel_treasury__treasury_transaction___fivetran_deleted %}
Boolean deleted
{% enddocs %}

{% docs deel_treasury__treasury_transaction___fivetran_synced %}
Timestamp fivetran sync
{% enddocs %}

# stg_deel_treasury__contracts

{% docs deel_treasury__contracts__contract_id %}
Contract id
{% enddocs %}

{% docs deel_treasury__contracts__client_profile_id %}
Client profile ID
{% enddocs %}

{% docs deel_treasury__contracts__creator_profile_id %}
Contract creator profile ID
{% enddocs %}

{% docs deel_treasury__contracts__contractor_profile_id %}
Profile ID of the contractor that is present on the platform
{% enddocs %}

{% docs deel_treasury__contracts__hris_profile_id %}
Related key to hris profile table
{% enddocs %}

{% docs deel_treasury__contracts__team_id %}
Team id
{% enddocs %}

{% docs deel_treasury__contracts__eor_team_id %}
Eor team id
{% enddocs %}

{% docs deel_treasury__contracts__template_id %}
Contract template ID
{% enddocs %}

{% docs deel_treasury__contracts__job_title_id %}
Job title ID
{% enddocs %}

{% docs deel_treasury__contracts__seniority_id %}

{% enddocs %}

{% docs deel_treasury__contracts__contract_oid %}
Hashid for using as a slug name
{% enddocs %}

{% docs deel_treasury__contracts__client_legal_entity_id %}

{% enddocs %}

{% docs deel_treasury__contracts__name %}
Display name
{% enddocs %}

{% docs deel_treasury__contracts__state %}
State of country for this contract
{% enddocs %}

{% docs deel_treasury__contracts__job_title_name %}

{% enddocs %}

{% docs deel_treasury__contracts__contract_type %}
Contract's type
{% enddocs %}

{% docs deel_treasury__contracts__first_sign %}

{% enddocs %}

{% docs deel_treasury__contracts__status %}
Contract''s current status
{% enddocs %}

{% docs deel_treasury__contracts__currency %}
Currency to use for this contract
{% enddocs %}

{% docs deel_treasury__contracts__country %}
Country for this contract
{% enddocs %}

{% docs deel_treasury__contracts__timezone %}
Selected timezone of contract
{% enddocs %}

{% docs deel_treasury__contracts__invited_client_email %}
Email of client when sending an invitation
{% enddocs %}

{% docs deel_treasury__contracts__note %}
Extra notes for contract, can be changed at any given moment
{% enddocs %}

{% docs deel_treasury__contracts__who_reports %}

{% enddocs %}

{% docs deel_treasury__contracts__invited_contractor_email %}

{% enddocs %}

{% docs deel_treasury__contracts__description %}
Description of contract
{% enddocs %}

{% docs deel_treasury__contracts__special_clause %}

{% enddocs %}

{% docs deel_treasury__contracts__client_signature %}
Client''s signature
{% enddocs %}

{% docs deel_treasury__contracts__pdf %}
If not empty - name of uploaded pdf file
{% enddocs %}

{% docs deel_treasury__contracts__attachment %}

{% enddocs %}

{% docs deel_treasury__contracts__data %}

{% enddocs %}

{% docs deel_treasury__contracts__termination_notice_days %}
When contract termination was requested
{% enddocs %}

{% docs deel_treasury__contracts__withholding_tax_percentage %}

{% enddocs %}

{% docs deel_treasury__contracts__approves %}

{% enddocs %}

{% docs deel_treasury__contracts__may_have_equity %}
True if for contractor potentially will be allocated equity
{% enddocs %}

{% docs deel_treasury__contracts__is_main_income %}
True if yearly contractor income from this contract > 75% valid for Spain
{% enddocs %}

{% docs deel_treasury__contracts__country_specific_check_items_done %}

{% enddocs %}

{% docs deel_treasury__contracts__signed_completion_date %}
When will this contract end
{% enddocs %}

{% docs deel_treasury__contracts__effective_date %}
When should this contract start
{% enddocs %}

{% docs deel_treasury__contracts__additional_information_reviewed_at %}

{% enddocs %}

{% docs deel_treasury__contracts__contractor_signature %}
Contractor''s signature
{% enddocs %}

{% docs deel_treasury__contracts__created_at %}

{% enddocs %}

{% docs deel_treasury__contracts__updated_at %}

{% enddocs %}

{% docs deel_treasury__contracts__deleted_at %}
Timestamp for deleted status
{% enddocs %}

{% docs deel_treasury__contracts___fivetran_deleted %}
Boolean deleted at field
{% enddocs %}

{% docs deel_treasury__contracts___fivetran_synced %}
Timestamp fivetran synced
{% enddocs %}

{% docs deel_treasury__contracts__completed_at %}
When was this contract completed 
{% enddocs %}

{% docs deel_treasury__contracts__completion_date %}
When did this contract end
{% enddocs %}

{% docs deel_treasury__contracts__client_signed_at %}
When did client signed the contract
{% enddocs %}

{% docs deel_treasury__contracts__contractor_signed_at %}
When did contractor signed the contract
{% enddocs %}

# stg_deel_treasury__currencies

{% docs deel_treasury__currencies__currency_id %}
Currency id
{% enddocs %}

{% docs deel_treasury__currencies__code %}
Currency code
{% enddocs %}

{% docs deel_treasury__currencies__name %}
Name of currency
{% enddocs %}

{% docs deel_treasury__currencies__type %}

{% enddocs %}

{% docs deel_treasury__currencies__created_at %}

{% enddocs %}

{% docs deel_treasury__currencies__deleted_at %}
Timestamp deleted at
{% enddocs %}

{% docs deel_treasury__currencies___fivetran_deleted %}
Boolean fivetran deleted field 
{% enddocs %}

{% docs deel_treasury__currencies___fivetran_synced %}
Timestamp fivetran synced
{% enddocs %}

# stg_deel_treasury__external_accounts

{% docs deel_treasury__external_accounts__external_financial_account_id %}
External financial Id
{% enddocs %}

{% docs deel_treasury__external_accounts__external_legal_entity_id %}
External Legal Entity Id
{% enddocs %}

{% docs deel_treasury__external_accounts__name %}
Name
{% enddocs %}

{% docs deel_treasury__external_accounts__metadata %}
Metadata
{% enddocs %}

{% docs deel_treasury__external_accounts__swift %}
SWIFT
{% enddocs %}

{% docs deel_treasury__external_accounts__account_number %}
Account Number
{% enddocs %}

{% docs deel_treasury__external_accounts__iban %}
IBAN
{% enddocs %}

{% docs deel_treasury__external_accounts___fivetran_deleted %}
Boolean fivetran deleted
{% enddocs %}

{% docs deel_treasury__external_accounts__created_at %}

{% enddocs %}

{% docs deel_treasury__external_accounts__updated_at %}

{% enddocs %}

{% docs deel_treasury__external_accounts__deleted_at %}
Timestamp for deleted fields
{% enddocs %}

{% docs deel_treasury__external_accounts___fivetran_synced %}
Timestamp fivetran sync
{% enddocs %}

# stg_deel_treasury__accounts

{% docs deel_treasury__accounts__financial_account_id %}

{% enddocs %}

{% docs deel_treasury__accounts__treasury_legal_entity_id %}
Deel Entity
{% enddocs %}

{% docs deel_treasury__accounts__currency_id %}
Currency
{% enddocs %}

{% docs deel_treasury__accounts__financial_institution_id %}
Financial Institution
{% enddocs %}

{% docs deel_treasury__accounts__netsuite_account_id %}
Netsuite account id
{% enddocs %}

{% docs deel_treasury__accounts__master_financial_account_id %}
Master financial account id
{% enddocs %}

{% docs deel_treasury__accounts__account_use %}
Account Use
{% enddocs %}

{% docs deel_treasury__accounts__account_type %}
Account Type
{% enddocs %}

{% docs deel_treasury__accounts__account_status %}

{% enddocs %}

{% docs deel_treasury__accounts__name %}
Friendly Name
{% enddocs %}

{% docs deel_treasury__accounts__iban %}
IBAN
{% enddocs %}

{% docs deel_treasury__accounts__swift %}
SWIFT
{% enddocs %}

{% docs deel_treasury__accounts__account_number %}
Account Number
{% enddocs %}

{% docs deel_treasury__accounts__routing_number %}
Routing Number/ABA
{% enddocs %}

{% docs deel_treasury__accounts___fivetran_deleted %}
Boolean fivetran deleted field
{% enddocs %}

{% docs deel_treasury__accounts__opened_at %}
Opening Date
{% enddocs %}

{% docs deel_treasury__accounts__created_at %}

{% enddocs %}

{% docs deel_treasury__accounts__updated_at %}
Updated at timestamp
{% enddocs %}

{% docs deel_treasury__accounts__deleted_at %}
Timestamp for deleted field
{% enddocs %}

{% docs deel_treasury__accounts___fivetran_synced %}
Timestamp for fivetran sync
{% enddocs %}

# stg_deel_treasury__institutions

{% docs deel_treasury__institutions__financial_institution_id %}

{% enddocs %}

{% docs deel_treasury__institutions__country %}

{% enddocs %}

{% docs deel_treasury__institutions__address %}

{% enddocs %}

{% docs deel_treasury__institutions__city %}

{% enddocs %}

{% docs deel_treasury__institutions__type %}
Type
{% enddocs %}

{% docs deel_treasury__institutions__legal_name %}
Legal name
{% enddocs %}

{% docs deel_treasury__institutions__provider %}

{% enddocs %}

{% docs deel_treasury__institutions__state %}
State
{% enddocs %}

{% docs deel_treasury__institutions__zip_code %}
Zipe code
{% enddocs %}

{% docs deel_treasury__institutions___fivetran_deleted %}
Boolean deleted at field
{% enddocs %}

{% docs deel_treasury__institutions__created_at %}
Created at timestamp
{% enddocs %}

{% docs deel_treasury__institutions__updated_at %}
Updated at timestamp
{% enddocs %}

{% docs deel_treasury__institutions__deleted_at %}
Deleted at timestamp
{% enddocs %}

{% docs deel_treasury__institutions___fivetran_synced %}
Timestamp fivetran synced
{% enddocs %}

# stg_deel_treasury__financial_transactions

{% docs deel_treasury__financial_transactions__financial_transaction_id %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__financial_account_id %}
Financial Account
{% enddocs %}

{% docs deel_treasury__financial_transactions__reconciliation_id %}
Reconciliation
{% enddocs %}

{% docs deel_treasury__financial_transactions__creator_id %}
Added by
{% enddocs %}

{% docs deel_treasury__financial_transactions__currency %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__creator_type %}
Added by type
{% enddocs %}

{% docs deel_treasury__financial_transactions__provider_ref %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__description %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__provider %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__direction %}
Direction of transaction
{% enddocs %}

{% docs deel_treasury__financial_transactions__counter_party_currency %}
The currency the other party gets/sent
{% enddocs %}

{% docs deel_treasury__financial_transactions__provider_tax_fee %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__provider_tax_fee_currency %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__provider_official_fx_rate %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__provider_fx_rate %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__amount %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__account_no %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__usd_amount %}

{% enddocs %}

{% docs deel_treasury__financial_transactions__counter_party_amount %}
The amount the other party gets/sent after/before fx and fees
{% enddocs %}

{% docs deel_treasury__financial_transactions__fee %}
Applied fees on transaction, included in amount
{% enddocs %}

{% docs deel_treasury__financial_transactions__tax_fee %}
Tax fee
{% enddocs %}

{% docs deel_treasury__financial_transactions__market_fx_rate %}
Market FX rate at transaction date
{% enddocs %}

{% docs deel_treasury__financial_transactions__provider_rate %}
FX rate set by provider
{% enddocs %}

{% docs deel_treasury__financial_transactions___fivetran_deleted %}
Boolean fivetran deleted
{% enddocs %}

{% docs deel_treasury__financial_transactions__created_at %}
Created at timestamp
{% enddocs %}

{% docs deel_treasury__financial_transactions__deleted_at %}
Deleted field timestamp
{% enddocs %}

{% docs deel_treasury__financial_transactions___fivetran_synced %}
Timestamp fivetran synced
{% enddocs %}

# stg_deel_treasury__forecast_facts

{% docs deel_treasury__forecast_facts__forecast_fact_id %}

{% enddocs %}

{% docs deel_treasury__forecast_facts__financial_account_id %}
Financial account id
{% enddocs %}

{% docs deel_treasury__forecast_facts__forecast_category_id %}
ID for the prediction subject, ie GER-EUR. Used for de-duplication
{% enddocs %}

{% docs deel_treasury__forecast_facts__metadata %}
Variant data
{% enddocs %}

{% docs deel_treasury__forecast_facts__forecast_type %}
What are we predicting, ie EOR_NET_SALARY
{% enddocs %}

{% docs deel_treasury__forecast_facts__amount %}
Predicted amount. Negative for Debit, Positive for Credit
{% enddocs %}

{% docs deel_treasury__forecast_facts__deleted_at %}
Deleted at timestamp
{% enddocs %}

{% docs deel_treasury__forecast_facts__created_at %}
Created at timestamp
{% enddocs %}

{% docs deel_treasury__forecast_facts__forecast_date %}

{% enddocs %}

{% docs deel_treasury__forecast_facts___fivetran_deleted %}
Timestamp fivetran deleted
{% enddocs %}

{% docs deel_treasury__forecast_facts___fivetran_synced %}
Timestamp for fivetran sync
{% enddocs %}

# stg_deel_treasury__forecasts

{% docs deel_treasury__forecasts__forecast_fact_id %}

{% enddocs %}

{% docs deel_treasury__forecasts__financial_account_id %}

{% enddocs %}

{% docs deel_treasury__forecasts__forecast_category_id %}
ID for the prediction subject, ie GER-EUR. Used for de-duplication
{% enddocs %}

{% docs deel_treasury__forecasts__forecast_type %}
What are we predicting, ie EOR_NET_SALARY
{% enddocs %}

{% docs deel_treasury__forecasts__amount %}
Predicted amount. Negative for Debit, Positive for Credit
{% enddocs %}

{% docs deel_treasury__forecasts__deleted_at %}

{% enddocs %}

{% docs deel_treasury__forecasts__created_at %}

{% enddocs %}

{% docs deel_treasury__forecasts__forecast_date %}

{% enddocs %}

{% docs deel_treasury__forecasts___fivetran_deleted %}
Timestamp fivetran deleted
{% enddocs %}

{% docs deel_treasury__forecasts___fivetran_synced %}
Timestamp for fivetran sync
{% enddocs %}

# stg_deel_treasury__funding_account_mappings
{% docs deel_treasury__funding_account_mappings__funding_account_mappings_id %}
pk
{% enddocs %}

{% docs deel_treasury__funding_account_mappings__receiver_financial_account_id %}
Id of the receiver financial account
{% enddocs %}

{% docs deel_treasury__funding_account_mappings__sender_financial_account_id %}
Id of the sender financial account
{% enddocs %}

{% docs deel_treasury__funding_account_mappings__sender_currency_id %}
Sender currency used for the transfer
{% enddocs %}

{% docs deel_treasury__funding_account_mappings__creator_id %}
Added by
{% enddocs %}

{% docs deel_treasury__funding_account_mappings__payment_type %}
Type of payment (JPM_LIQUIDITY_POOL, JPM_SWIFT, WISE, MERCURY, JPM_ACH,BREX)
{% enddocs %}

{% docs deel_treasury__funding_account_mappings__created_at %}
Created at
{% enddocs %}

{% docs deel_treasury__funding_account_mappings__updated_at %}
Updated at
{% enddocs %}

# stg_deel_treasury__funding_tasks
{% docs deel_treasury__funding_tasks__funding_tasks_id %}
pk
{% enddocs %}

{% docs deel_treasury__funding_tasks__financial_account_id %}
Reference to financial account
{% enddocs %}

{% docs deel_treasury__funding_tasks__country_code %}
FK to country code for the funding task
{% enddocs %}

{% docs deel_treasury__funding_tasks__funding_status %}
The status of the funding (INSUFFICIENT, FUNDED, EXECUTING)
{% enddocs %}

{% docs deel_treasury__funding_tasks__funding_type %}
The type of the funding (INTERNAL, EXTERNAL)
{% enddocs %}

{% docs deel_treasury__funding_tasks__payout_type %}
The payout type of the funding (EOR_OFFCYCLE, GP_LIABILITIES, EOR_SALARY, GP_SALARY, EOR_LIABILITIES)
{% enddocs %}

{% docs deel_treasury__funding_tasks__product %}
The product of the account (EOR, GP)
{% enddocs %}

{% docs deel_treasury__funding_tasks__amount_total %}
Total amount that should be paid from this account for this funding task.
{% enddocs %}

{% docs deel_treasury__funding_tasks__buffer_percent %}
Buffer percent used for forecast calculation. Min 0, Max 100.
{% enddocs %}

{% docs deel_treasury__funding_tasks__funded_amount %}
The amount funded for this account on this month through the platform.
{% enddocs %}

{% docs deel_treasury__funding_tasks__external_funded_amount %}
	
Buffer percent used for forecast calculation. Min 0, Max 100.
{% enddocs %}

{% docs deel_treasury__funding_tasks__previous_month_salaries_total %}
Previous month salaries total paid from this account.
{% enddocs %}

{% docs deel_treasury__funding_tasks__previous_month_liabilities_total %}
Previous month liabilities total paid from this account.
{% enddocs %}

{% docs deel_treasury__funding_tasks__mark_as_funded %}
Flag to be used to mark account as funded although forecast amount > funded amount.
{% enddocs %}

{% docs deel_treasury__funding_tasks__cycle %}
The month for forecasting
{% enddocs %}

{% docs deel_treasury__funding_tasks__due_at %}
The due date when task must be funded.
{% enddocs %}

{% docs deel_treasury__funding_tasks__external_funded_at %}
The month for forecasting.
{% enddocs %}

{% docs deel_treasury__funding_tasks__created_at %}
Created at
{% enddocs %}

{% docs deel_treasury__funding_tasks__updated_at %}
Updated at
{% enddocs %}


# stg_deel_treasury__fx_orders
{% docs deel_treasury__fx_orders__fx_orders_id %}
Fx orders unique id
{% enddocs %}

{% docs deel_treasury__fx_orders__approver_id %}
Approved by id 
{% enddocs %}

{% docs deel_treasury__fx_orders__compensating_order_id %}
HEDGE FX Order id, compensating this CLIENT FX Order
{% enddocs %}

{% docs deel_treasury__fx_orders__creator_id %}
Creator id
{% enddocs %}

{% docs deel_treasury__fx_orders__destination_currency_id %}
Destination Currency
{% enddocs %}

{% docs deel_treasury__fx_orders__destination_financial_account_id %}
Destination Financial Account
{% enddocs %}

{% docs deel_treasury__fx_orders__destination_transaction_id %}
FK to a transaction that represents money we get from the FX
{% enddocs %}

{% docs deel_treasury__fx_orders__fee_currency_id %}
The currency of applied fees on order
{% enddocs %}

{% docs deel_treasury__fx_orders__invoice_id %}
References the public.invoice.id if the FX Order was created to reflect contractor's invoice involving FX
{% enddocs %}

{% docs deel_treasury__fx_orders__payment_id %}
References the payments.Payment.id if the FX Order was created to reflect contractor's withdrawal involving FX
{% enddocs %}

{% docs deel_treasury__fx_orders__source_currency_id %}
Source Currency
{% enddocs %}

{% docs deel_treasury__fx_orders__source_financial_account_id %}
Source Financial Account
{% enddocs %}

{% docs deel_treasury__fx_orders__source_transaction_id %}
FK to a transaction that represents money we use to buy the FX
{% enddocs %}

{% docs deel_treasury__fx_orders__withdrawal_id %}
References the public.withdrawal.id if the FX Order was created to reflect contractor's withdrawal involving FX
{% enddocs %}

{% docs deel_treasury__fx_orders__country %}
Country code where the money were sent
{% enddocs %}

{% docs deel_treasury__fx_orders__creator_type %}
FX Creator type
{% enddocs %}

{% docs deel_treasury__fx_orders__kind %}
Kind of the order; can be one of: CLIENT (internal) or HEDGE (external)
{% enddocs %}

{% docs deel_treasury__fx_orders__product %}
Product used for payment type (GP, Contractors, EOR, General)
{% enddocs %}

{% docs deel_treasury__fx_orders__region %}
Region for the trade (EMEA, APAC, NA, AFRICA, LATAM)
{% enddocs %}

{% docs deel_treasury__fx_orders__status %}
FX status: Approved, Reversed, In-Progress, Pending-Correction, Under-Review, Reconciled, Requested, Booked
{% enddocs %}

{% docs deel_treasury__fx_orders__trading_platform %}
The platform used for trading
{% enddocs %}

{% docs deel_treasury__fx_orders__trading_side %}
Buy or sell fx operation
{% enddocs %}

{% docs deel_treasury__fx_orders__destination_amount %}
Buy Amount
{% enddocs %}

{% docs deel_treasury__fx_orders__exchange_rate %}
FX Exchange Rate
{% enddocs %}

{% docs deel_treasury__fx_orders__fee_amount %}
The amount of applied fees on order
{% enddocs %}

{% docs deel_treasury__fx_orders__fixer_rate %}
Fixer FX Rate
{% enddocs %}

{% docs deel_treasury__fx_orders__fixer_source_amount %}
Fixer Converted Amount
{% enddocs %}

{% docs deel_treasury__fx_orders__source_amount %}
Sell Amount
{% enddocs %}

{% docs deel_treasury__fx_orders__created_at %}
FX created at date
{% enddocs %}

{% docs deel_treasury__fx_orders__cycle %}
In what cycle (month and year) we want to make the trade
{% enddocs %}

{% docs deel_treasury__fx_orders__trade_date %}
When we want to make the trade
{% enddocs %}

{% docs deel_treasury__fx_orders__value_date %}
The date when the value was determined
{% enddocs %}

{% docs deel_treasury__fx_orders__execute_trade_result %}
Execute Trade Result
{% enddocs %}

{% docs deel_treasury__fx_orders__quotes %}
Trades quotes
{% enddocs %}

# stg_deel_treasury__legal_entities

{% docs deel_treasury__legal_entities__treasury_legal_entity_id %}

{% enddocs %}

{% docs deel_treasury__legal_entities__owner_user_id %}

{% enddocs %}

{% docs deel_treasury__legal_entities__legal_entity_id %}

{% enddocs %}

{% docs deel_treasury__legal_entities__vat_id %}

{% enddocs %}

{% docs deel_treasury__legal_entities__address %}

{% enddocs %}

{% docs deel_treasury__legal_entities__city %}

{% enddocs %}

{% docs deel_treasury__legal_entities__display_name %}
Display Name
{% enddocs %}

{% docs deel_treasury__legal_entities__legal_name %}

{% enddocs %}

{% docs deel_treasury__legal_entities__country %}

{% enddocs %}

{% docs deel_treasury__legal_entities__state %}

{% enddocs %}

{% docs deel_treasury__legal_entities__tax_code %}

{% enddocs %}

{% docs deel_treasury__legal_entities__zip_code %}
Zip Code
{% enddocs %}

{% docs deel_treasury__legal_entities___fivetran_deleted %}

{% enddocs %}

{% docs deel_treasury__legal_entities__created_at %}

{% enddocs %}

{% docs deel_treasury__legal_entities__updated_at %}

{% enddocs %}

{% docs deel_treasury__legal_entities__deleted_at %}
Timestamp fivetran deleted
{% enddocs %}

{% docs deel_treasury__legal_entities__fivetran_synced %}
Timestamp for fivetran sync
{% enddocs %}

# stg_deel_treasury__reconciliation_transaction_tags

{% docs deel_treasury__reconciliation_transaction_tags__reconciliation_transaction_tag_id %}

{% enddocs %}

{% docs deel_treasury__reconciliation_transaction_tags__tag_id %}

{% enddocs %}

{% docs deel_treasury__reconciliation_transaction_tags__reconciliation_id %}

{% enddocs %}

{% docs deel_treasury__reconciliation_transaction_tags___fivetran_deleted %}

{% enddocs %}

{% docs deel_treasury__reconciliation_transaction_tags__deleted_at %}
Timestamp fivetran deleted
{% enddocs %}

{% docs deel_treasury__reconciliation_transaction_tags___fivetran_synced %}
Timestamp for fivetran sync
{% enddocs %}

# stg_deel_treasury__reconciliations

{% docs deel_treasury__treasury__reconciliations__reconciliation_id %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__external_financial_account_id %}
External Financial Account
{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__receiver_id %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__netsuite_journal_entry_id %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__deel_platform_id %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__explanation %}
Explanation
{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__type %}
Reconciliation type
{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__attachment_counter_party_amount %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__attachment_counter_party_currency %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__attachment_amount %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__attachment_fx_rate %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__attachment_currency %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__deel_platform_type %}
Deel Platform type
{% enddocs %}

{% docs deel_treasury__treasury__reconciliations___fivetran_deleted %}
Boolean deleted field
{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__is_reconciled %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__created_at %}

{% enddocs %}

{% docs deel_treasury__treasury__reconciliations__deleted_at %}
Timestamp fivetran deleted
{% enddocs %}

{% docs deel_treasury__treasury__reconciliations___fivetran_synced %}
Timestamp for fivetran sync
{% enddocs %}

# stg_deel_treasury__tags

{% docs deel_treasury__treasury_tags__tag_id %}

{% enddocs %}

{% docs deel_treasury__treasury_tags__name %}
Name
{% enddocs %}

{% docs deel_treasury__treasury_tags__comment %}
Comment
{% enddocs %}

{% docs deel_treasury__treasury_tags__fivetran_deleted %}
Boolean deleted field
{% enddocs %}

{% docs deel_treasury__treasury_tags__created_at %}

{% enddocs %}

{% docs deel_treasury__treasury_tags__updated_at %}

{% enddocs %}

{% docs deel_treasury__treasury_tags__deleted_at %}
Timestamp fivetran deleted
{% enddocs %}

{% docs deel_treasury__treasury_tags__fivetran_synced %}
Timestamp for fivetran sync
{% enddocs %}

# stg_deel_treasury__transfers
{% docs deel_treasury__transfers__transfers_id %}
pk
{% enddocs %}

{% docs deel_treasury__transfers__authorizer_id %}
Authorised by
{% enddocs %}

{% docs deel_treasury__transfers__currency_id %}
Currency used for the transfer
{% enddocs %}

{% docs deel_treasury__transfers__creator_id %}
Added by
{% enddocs %}

{% docs deel_treasury__transfers__funding_account_mapping_id %}
Id of the funding account mapping based on which transfer was created
{% enddocs %}

{% docs deel_treasury__transfers__source_financial_account_id %}
Id of the sender financial account
{% enddocs %}

{% docs deel_treasury__transfers__destination_financial_account_id %}
Id of the receiver financial account
{% enddocs %}

{% docs deel_treasury__transfers__incoming_financial_transaction_id %}
Id of the incoming financial transaction
{% enddocs %}

{% docs deel_treasury__transfers__outgoing_financial_transaction_id %}
Id of the outgoing financial transaction
{% enddocs %}

{% docs deel_treasury__transfers__status %}
Status of the money transfer (EXECUTED, NEW, REJECTED, FAILED, PROCESSING)
{% enddocs %}

{% docs deel_treasury__transfers__client_ref %}
Unique, client reference of the transfer, sent to transfer provider and stored in payments.Payment.clientRef
{% enddocs %}

{% docs deel_treasury__transfers__creator_type %}
Added by type (Admin, System)
{% enddocs %}

{% docs deel_treasury__transfers__amount %}
Amount of money to be transferred
{% enddocs %}

{% docs deel_treasury__transfers__authorised_at %}
When the transfer was authorised
{% enddocs %}

{% docs deel_treasury__transfers__created_at %}
Created at
{% enddocs %}

{% docs deel_treasury__transfers__updated_at %}
Updated at
{% enddocs %}

# stg_deel_treasury__users

{% docs deel_treasury__treasury_users__user_id %}

{% enddocs %}

{% docs deel_treasury__treasury_users__email %}
Email
{% enddocs %}

{% docs deel_treasury__treasury_users___fivetran_deleted %}
Boolean deleted field
{% enddocs %}

{% docs deel_treasury__treasury_users__created_at %}

{% enddocs %}

{% docs deel_treasury__treasury_users__deleted_at %}
Timestamp fivetran deleted
{% enddocs %}

{% docs deel_treasury__treasury_users___fivetran_synced %}
Timestamp for fivetran sync
{% enddocs %}

# stg_financial_account_locks

{% docs deel_treasury__financial_account_locks__id %}
unique ID for locking db
{% enddocs %}

{% docs deel_treasury__financial_account_locks__financial_account_id %}
financial account id unique to an entity
{% enddocs %}

{% docs deel_treasury__financial_account_locks__opening_balance %}
opening balance
{% enddocs %}

{% docs deel_treasury__financial_account_locks__closing_balance %}
closing balance
{% enddocs %}

{% docs deel_treasury__financial_account_locks__balance_diff %}
diff between opening and closing balance
{% enddocs %}

{% docs deel_treasury__financial_account_locks__transactions_count %}
count of transactions within cycle
{% enddocs %}

{% docs deel_treasury__financial_account_locks__transactions_total %}
transaction total amount
{% enddocs %}

{% docs deel_treasury__financial_account_locks__balance_transactions_diff %}
transaction difference
{% enddocs %}

{% docs deel_treasury__financial_account_locks__balance_transactions_match %}

{% enddocs %}

{% docs deel_treasury__financial_account_locks__is_locked %}
boolean value to determine whether account is locked or not
{% enddocs %}

{% docs deel_treasury__financial_account_locks__cycle %}
monthly cycle
{% enddocs %}

{% docs deel_treasury__financial_account_locks__created_at %}
created at timestamp
{% enddocs %}

{% docs deel_treasury__financial_account_locks__updated_at %}
updated at timestamp
{% enddocs %}

{% docs deel_treasury__financial_account_locks__fivetran_updated %}
fivevtran updated at timestamp
{% enddocs %}

{% docs deel_treasury__financial_account_locks__fivetran_deleted %}
fivetran deleted at timestamp
{% enddocs %}

